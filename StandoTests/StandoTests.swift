//
//  StandoTests.swift
//  StandoTests
//
//  Created by Max Wo on 7/14/2023.
//  Updated by Max Pereira on 4/16/2026.
//

import XCTest
@testable import Stando

final class StandoTests: XCTestCase {
    private let testDefaultsKeys = [
        SettingConstants.isPausingWithExternalDisplayConnection,
        SettingConstants.isSendingExternalDisplayNotifications,
        SettingConstants.isPausingWithScreenLock,
        SettingConstants.isPausingOnSleep,
        SettingConstants.isPausingAtLaunch
    ]

    override func setUpWithError() throws {
        let defaults = UserDefaults.standard

        for key in testDefaultsKeys {
            defaults.removeObject(forKey: key)
        }

        defaults.set(true, forKey: SettingConstants.isPausingWithExternalDisplayConnection)
        defaults.set(false, forKey: SettingConstants.isSendingExternalDisplayNotifications)
        defaults.set(false, forKey: SettingConstants.isPausingWithScreenLock)
        defaults.set(false, forKey: SettingConstants.isPausingOnSleep)
        defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)
    }

    override func tearDownWithError() throws {
        let defaults = UserDefaults.standard

        for key in testDefaultsKeys {
            defaults.removeObject(forKey: key)
        }
    }

    @MainActor
    func testRapidExternalDisplayReconnectDoesNotPause() async throws {
        var isExternalDisplayConnected = true
        let model = MovementModel(
            isPaused: false,
            externalDisplayStateProvider: { isExternalDisplayConnected },
            externalDisplayChangeDebounceInterval: 0.05
        )

        isExternalDisplayConnected = false
        NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)

        isExternalDisplayConnected = true
        NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)

        try await Task.sleep(nanoseconds: 150_000_000)

        XCTAssertFalse(model.isPaused)
    }

    @MainActor
    func testExternalDisplayDisconnectPausesAndReconnectResumes() async throws {
        var isExternalDisplayConnected = true
        let model = MovementModel(
            isPaused: false,
            externalDisplayStateProvider: { isExternalDisplayConnected },
            externalDisplayChangeDebounceInterval: 0.05
        )

        isExternalDisplayConnected = false
        NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)

        try await Task.sleep(nanoseconds: 150_000_000)

        XCTAssertTrue(model.isPaused)

        isExternalDisplayConnected = true
        NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)

        try await Task.sleep(nanoseconds: 150_000_000)

        XCTAssertFalse(model.isPaused)
    }
}
