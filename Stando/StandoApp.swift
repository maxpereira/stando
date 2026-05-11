//
//  StandoApp.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import UserNotifications

@main
struct StandoApp: App {
    @StateObject private var movementModel = MovementModel()
    @AppStorage(SettingConstants.isShowingCountdownInMenuBar) private var isShowingCountdownInMenuBar = false

    private var menuBarImageName: String {
        if movementModel.isPaused {
            return "pause"
        }

        return movementModel.isSitting ? "figure.seated.side" : "figure.stand"
    }

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) {_, _ in }
    }

    var body: some Scene {
        Settings {
            SettingsView()
                .environmentObject(movementModel)
        }
        .defaultLaunchBehavior(.suppressed)

        MenuBarExtra {
            PopoverView()
                .environmentObject(movementModel)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: menuBarImageName)

                if isShowingCountdownInMenuBar {
                    Text(movementModel.formattedRemainingTime)
                        .monospacedDigit()
                } else {
                    EmptyView()
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
