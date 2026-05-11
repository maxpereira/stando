//
//  PostureModel.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import Combine
import UserNotifications

enum Posture {
    case sitting, standing
}

class MovementModel: ObservableObject {
    @AppStorage(SettingConstants.isSittingAtLaunch) private var isSittingAtLaunch = true
    @AppStorage(SettingConstants.isPausingAtLaunch) private var isPausingAtLaunch = false
    @AppStorage(SettingConstants.isPausingOnSleep) private var isPausingOnSleep = true
    @AppStorage(SettingConstants.isPausingWithScreenLock) private var isPausingWithScreenLock = false
    @AppStorage(SettingConstants.isPausingWithExternalDisplayConnection) private var isPausingWithExternalDisplayConnection = false
    @AppStorage(SettingConstants.isPausingAtEndOfMovement) private var isPausingAtEndOfMovement = false
    @AppStorage(SettingConstants.isSendingMovementNotifications) private var isSendingMovementNotifications = true
    @AppStorage(SettingConstants.isSendingScreenLockNotifications) private var isSendingScreenLockNotifications = true
    @AppStorage(SettingConstants.isSendingExternalDisplayNotifications) private var isSendingExternalDisplayNotifications = true
    @AppStorage(SettingConstants.isResettingActivityCountersDaily) private var isResettingActivityCountersDaily = false
    @AppStorage(SettingConstants.sitDurationSeconds) private var sitDurationSeconds = 900
    @AppStorage(SettingConstants.standDurationSeconds) private var standDurationSeconds = 2700
    @AppStorage(SettingConstants.totalSitDurationSeconds) private var persistedTotalSitDurationSeconds = 0
    @AppStorage(SettingConstants.totalStandDurationSeconds) private var persistedTotalStandDurationSeconds = 0
    @AppStorage(SettingConstants.allTimeTotalSitDurationSeconds) private var persistedAllTimeTotalSitDurationSeconds = 0
    @AppStorage(SettingConstants.allTimeTotalStandDurationSeconds) private var persistedAllTimeTotalStandDurationSeconds = 0
    @AppStorage(SettingConstants.lastActivityCountersResetDate) private var lastActivityCountersResetDate = ""
    @AppStorage(SettingConstants.notificationSoundPath) private var notificationSoundPath = "Default"
    @AppStorage(SettingConstants.isUsingCustomSitNotificationMessage) private var isUsingCustomSitNotificationMessage = false
    @AppStorage(SettingConstants.customSitNotificationMessage) private var customSitNotificationMessage = ""
    @AppStorage(SettingConstants.isUsingCustomStandNotificationMessage) private var isUsingCustomStandNotificationMessage = false
    @AppStorage(SettingConstants.customStandNotificationMessage) private var customStandNotificationMessage = ""

    @Published var posture: Posture
    @Published var durationSeconds: Int
    @Published var isPaused: Bool
    @Published var totalSitDurationSeconds: Int
    @Published var totalStandDurationSeconds: Int
    @Published var targetDurationSeconds: Int
    @Published var progressDisplayDurationSeconds: Int

    private var timer: AnyCancellable?
    private var distributedNotificationObservers: [NSObjectProtocol] = []
    private var workspaceNotificationObservers: [NSObjectProtocol] = []
    private var notificationObservers: [NSObjectProtocol] = []
    private var didPauseForScreenLock = false
    private var didPauseForSleep = false
    private var didPauseForMissingExternalDisplay = false
    private var wasRunningBeforeSleep = false
    private var isSleeping = false
    private var isScreenLocked = false
    private var lastExternalDisplayConnectedState: Bool?
    private var isPinnedAtZero = false
    private var pendingExternalDisplayChangeWorkItem: DispatchWorkItem?
    private var pendingExternalDisplayChangeID = UUID()
    private let externalDisplayStateProvider: () -> Bool
    private let externalDisplayChangeDebounceInterval: TimeInterval

    var isSitting: Bool {
        posture == Posture.sitting
    }

    var currentMovementDurationSeconds: Int {
        isSitting ? sitDurationSeconds : standDurationSeconds
    }

    var remainingDurationSeconds: Int {
        max(targetDurationSeconds - durationSeconds, 0)
    }

    var formattedRemainingTime: String {
        String(format: "%02d:%02d", remainingDurationSeconds / 60, remainingDurationSeconds % 60)
    }

    init(
        posture: Posture = Posture.sitting,
        durationSeconds: Int = 0,
        isPaused: Bool = true,
        timer: AnyCancellable? = nil,
        totalSitDurationSeconds: Int = 0,
        totalStandDurationSeconds: Int = 0,
        externalDisplayStateProvider: @escaping () -> Bool = MovementModel.defaultExternalDisplayStateProvider,
        externalDisplayChangeDebounceInterval: TimeInterval = 0.25
    ) {
        self.posture = posture
        self.durationSeconds = durationSeconds
        self.isPaused = isPaused
        self.timer = timer
        self.totalSitDurationSeconds = totalSitDurationSeconds
        self.totalStandDurationSeconds = totalStandDurationSeconds
        self.targetDurationSeconds = durationSeconds
        self.progressDisplayDurationSeconds = durationSeconds
        self.externalDisplayStateProvider = externalDisplayStateProvider
        self.externalDisplayChangeDebounceInterval = externalDisplayChangeDebounceInterval

        self.posture = isSittingAtLaunch ? Posture.sitting : Posture.standing
        self.targetDurationSeconds = currentMovementDurationSeconds
        self.progressDisplayDurationSeconds = currentMovementDurationSeconds

        if totalSitDurationSeconds == 0 {
            self.totalSitDurationSeconds = persistedTotalSitDurationSeconds
        }

        if totalStandDurationSeconds == 0 {
            self.totalStandDurationSeconds = persistedTotalStandDurationSeconds
        }

        syncPersistedTotals()
        resetActivityCountersIfNeeded()

        if !isPausingAtLaunch {
            start()
        }

        distributedNotificationObservers = [
            DistributedNotificationCenter.default().addObserver(
                forName: Notification.Name("com.apple.screenIsLocked"),
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.handleScreenLock()
            },
            DistributedNotificationCenter.default().addObserver(
                forName: Notification.Name("com.apple.screenIsUnlocked"),
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.handleScreenUnlock()
            }
        ]

        workspaceNotificationObservers = [
            NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.willSleepNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.handleSystemSleep()
            },
            NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.didWakeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.handleSystemWake()
            }
        ]

        notificationObservers = [
            NotificationCenter.default.addObserver(
                forName: NSApplication.didChangeScreenParametersNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.scheduleExternalDisplayChangeHandling()
            },
            NotificationCenter.default.addObserver(
                forName: UserDefaults.didChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.handleUserDefaultsChange()
            },
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name.NSCalendarDayChanged,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshDailyActivityCounters()
            },
            NotificationCenter.default.addObserver(
                forName: NSApplication.didBecomeActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshDailyActivityCounters()
            }
        ]

        handleExternalDisplayChange()
    }

    deinit {
        pendingExternalDisplayChangeWorkItem?.cancel()
        pause()

        for observer in distributedNotificationObservers {
            DistributedNotificationCenter.default().removeObserver(observer)
        }

        for observer in workspaceNotificationObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }

        for observer in notificationObservers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func sendMovementNotification() {
        NotificationUtility.sendNotification(
            title: "It's time to \(isSitting ? "sit down" : "stand up")!",
            subtitle: movementNotificationMessage(),
            sound: notificationSoundPath == "Default" ? UNNotificationSound.default : UNNotificationSound(named: UNNotificationSoundName(rawValue: notificationSoundPath))
        )
    }

    func start() {
        guard isPaused else {
            return
        }

        refreshDailyActivityCounters()
        didPauseForSleep = false

        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }

                self.refreshDailyActivityCounters()

                if self.isPinnedAtZero {
                    return
                }

                self.durationSeconds += 1

                if self.isSitting {
                    self.totalSitDurationSeconds += 1
                    self.persistedAllTimeTotalSitDurationSeconds += 1
                } else {
                    self.totalStandDurationSeconds += 1
                    self.persistedAllTimeTotalStandDurationSeconds += 1
                }

                self.syncPersistedTotals()

                if self.durationSeconds >= self.targetDurationSeconds {
                    self.next(sendNotification: true)
                }
            }

        isPaused = false
    }

    func pause() {
        timer?.cancel()

        timer = nil

        isPaused = true
    }

    func resume() {
        if isPinnedAtZero || remainingDurationSeconds == 0 {
            next()
            return
        }

        start()
    }

    func restart(isPausing: Bool = false) {
        pause()

        isPinnedAtZero = false
        durationSeconds = 0
        targetDurationSeconds = currentMovementDurationSeconds
        progressDisplayDurationSeconds = currentMovementDurationSeconds

        if !isPausing {
            start()
        }
    }

    func resetCurrentMovement() {
        restart(isPausing: isPaused)
    }

    func adjustRemainingTime(by adjustmentSeconds: Int) {
        let updatedRemainingDuration = max(remainingDurationSeconds + adjustmentSeconds, 0)

        if updatedRemainingDuration == 0 {
            targetDurationSeconds = durationSeconds
            isPinnedAtZero = true
            return
        }

        isPinnedAtZero = false
        targetDurationSeconds = durationSeconds + updatedRemainingDuration
        progressDisplayDurationSeconds = max(progressDisplayDurationSeconds, targetDurationSeconds)
    }

    func next(sendNotification: Bool = false, isPausing: Bool? = nil) {
        posture = isSitting ? Posture.standing : Posture.sitting

        restart(isPausing: isPausing ?? isPausingAtEndOfMovement)

        if sendNotification && isSendingMovementNotifications {
            sendMovementNotification()
        }
    }

    func clearActivityCounters() {
        totalSitDurationSeconds = 0
        totalStandDurationSeconds = 0
        lastActivityCountersResetDate = currentDayIdentifier()
        syncPersistedTotals()
    }

    func clearAllTimeTotals() {
        persistedAllTimeTotalSitDurationSeconds = 0
        persistedAllTimeTotalStandDurationSeconds = 0
    }

    private func handleExternalDisplayChange() {
        applyExternalDisplayConnectionState(externalDisplayStateProvider())
    }

    private func scheduleExternalDisplayChangeHandling() {
        guard !isSleeping else { return }

        pendingExternalDisplayChangeWorkItem?.cancel()
        let changeID = UUID()
        pendingExternalDisplayChangeID = changeID

        let workItem = DispatchWorkItem { [weak self] in
            guard self?.pendingExternalDisplayChangeID == changeID else {
                return
            }

            self?.handleExternalDisplayChange()
        }

        pendingExternalDisplayChangeWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + externalDisplayChangeDebounceInterval, execute: workItem)
    }

    private func applyExternalDisplayConnectionState(_ isExternalDisplayConnected: Bool) {
        pendingExternalDisplayChangeWorkItem = nil

        guard isPausingWithExternalDisplayConnection else {
            didPauseForMissingExternalDisplay = false
            lastExternalDisplayConnectedState = isExternalDisplayConnected
            return
        }

        defer {
            lastExternalDisplayConnectedState = isExternalDisplayConnected
        }

        if isExternalDisplayConnected {
            if didPauseForMissingExternalDisplay && lastExternalDisplayConnectedState == false && canAutoResumeAfterAutomaticPause(excluding: .externalDisplay) {
                resume()
                didPauseForMissingExternalDisplay = false
                sendStatusNotification(title: "Unpaused after external display connected", isEnabled: isSendingExternalDisplayNotifications)
            }
        } else if lastExternalDisplayConnectedState == true && !isPaused {
            pause()
            didPauseForMissingExternalDisplay = true
            sendStatusNotification(title: "Paused due to external display disconnection", isEnabled: isSendingExternalDisplayNotifications)
        }
    }

    private func handleScreenLock() {
        isScreenLocked = true

        guard isPausingWithScreenLock, !isPaused else {
            return
        }

        pause()
        didPauseForScreenLock = true
        sendStatusNotification(title: "Paused due to screen lock", isEnabled: isSendingScreenLockNotifications)
    }

    private func handleScreenUnlock() {
        isScreenLocked = false

        guard isPausingWithScreenLock, didPauseForScreenLock, canAutoResumeAfterAutomaticPause(excluding: .screenLock) else {
            return
        }

        resume()
        didPauseForScreenLock = false
        sendStatusNotification(title: "Unpaused after unlocking", isEnabled: isSendingScreenLockNotifications)
    }

    private func handleSystemSleep() {
        isSleeping = true
        wasRunningBeforeSleep = !isPaused

        guard !isPaused else {
            return
        }

        pause()

        if isPausingOnSleep {
            didPauseForSleep = true
        }
    }

    private func handleSystemWake() {
        isSleeping = false

        if wasRunningBeforeSleep && !isPausingOnSleep && canAutoResumeAfterAutomaticPause(excluding: .sleep) {
            start()
        } else if didPauseForSleep && !isScreenLocked && canAutoResumeAfterAutomaticPause(excluding: .sleep) {
            resume()
            didPauseForSleep = false
        }

        wasRunningBeforeSleep = false
        refreshDailyActivityCounters()
        scheduleExternalDisplayChangeHandling()
    }

    private func handleUserDefaultsChange() {
        resetActivityCountersIfNeeded()

        if !isPausingWithScreenLock {
            didPauseForScreenLock = false
        }

        if !isPausingOnSleep {
            didPauseForSleep = false
        }

        scheduleExternalDisplayChangeHandling()
    }

    private static func defaultExternalDisplayStateProvider() -> Bool {
        NSScreen.screens.contains { screen in
            guard let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else {
                return false
            }

            return CGDisplayIsBuiltin(displayID) == 0
        }
    }

    private func resetActivityCountersIfNeeded() {
        let today = currentDayIdentifier()

        guard isResettingActivityCountersDaily else {
            if lastActivityCountersResetDate.isEmpty {
                lastActivityCountersResetDate = today
            }

            return
        }

        if lastActivityCountersResetDate != today {
            clearActivityCounters()
        }
    }

    private func refreshDailyActivityCounters() {
        resetActivityCountersIfNeeded()
        syncPersistedTotals()
    }

    private func syncPersistedTotals() {
        persistedTotalSitDurationSeconds = totalSitDurationSeconds
        persistedTotalStandDurationSeconds = totalStandDurationSeconds
    }

    private func movementNotificationMessage() -> String? {
        if isSitting {
            let customMessage = customSitNotificationMessage.trimmingCharacters(in: .whitespacesAndNewlines)

            if isUsingCustomSitNotificationMessage && !customMessage.isEmpty {
                return customMessage
            }

            return MessageConstants.sitMessages.randomElement()
        }

        let customMessage = customStandNotificationMessage.trimmingCharacters(in: .whitespacesAndNewlines)

        if isUsingCustomStandNotificationMessage && !customMessage.isEmpty {
            return customMessage
        }

        return MessageConstants.standMessages.randomElement()
    }

    private func sendStatusNotification(title: String, isEnabled: Bool) {
        guard isEnabled else {
            return
        }

        NotificationUtility.sendNotification(
            title: title,
            subtitle: nil,
            sound: notificationSoundPath == "Default" ? UNNotificationSound.default : UNNotificationSound(named: UNNotificationSoundName(rawValue: notificationSoundPath))
        )
    }

    private func currentDayIdentifier() -> String {
        String(Int(Calendar.current.startOfDay(for: Date()).timeIntervalSince1970))
    }
}

private extension MovementModel {
    enum AutomaticPauseReason {
        case screenLock
        case sleep
        case externalDisplay
    }

    func canAutoResumeAfterAutomaticPause(excluding reason: AutomaticPauseReason) -> Bool {
        let hasScreenLockPause = reason == .screenLock ? false : didPauseForScreenLock
        let hasSleepPause = reason == .sleep ? false : didPauseForSleep
        let hasExternalDisplayPause = reason == .externalDisplay ? false : didPauseForMissingExternalDisplay

        return !hasScreenLockPause && !hasSleepPause && !hasExternalDisplayPause
    }
}
