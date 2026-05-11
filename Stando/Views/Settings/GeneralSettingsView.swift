//
//  GeneralSettingsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import LaunchAtLogin

struct GeneralSettingsView: View {
    @AppStorage(SettingConstants.isPausingAtLaunch) private var isPausingAtLaunch = false
    @AppStorage(SettingConstants.isPausingOnSleep) private var isPausingOnSleep = true
    @AppStorage(SettingConstants.isPausingWithScreenLock) private var isPausingWithScreenLock = false
    @AppStorage(SettingConstants.isPausingWithExternalDisplayConnection) private var isPausingWithExternalDisplayConnection = false
    @AppStorage(SettingConstants.isSittingAtLaunch) private var isSittingAtLaunch = true
    @AppStorage(SettingConstants.isPausingAtEndOfMovement) private var isPausingAtEndOfMovement = false
    @AppStorage(SettingConstants.isShowingCountdownInMenuBar) private var isShowingCountdownInMenuBar = false
    @AppStorage(SettingConstants.isAlwaysShowingAdjustmentControls) private var isAlwaysShowingAdjustmentControls = false
    @AppStorage(SettingConstants.sitDurationSeconds) private var sitDurationSeconds = 900
    @AppStorage(SettingConstants.standDurationSeconds) private var standDurationSeconds = 2700

    private var initialPostureSelection: Binding<String> {
        Binding(
            get: { isSittingAtLaunch ? "sit" : "stand" },
            set: { isSittingAtLaunch = $0 == "sit" }
        )
    }

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .trailing) {
                Text("Initial posture")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Auto-start")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Auto-play")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Sleep")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Screen lock")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("External display")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Take a break")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Menu bar icon")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Manual time adjustment")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Sit duration")
                    .frame(height: SettingViewConstants.frameHeight)
                Text("Stand duration")
                    .frame(height: SettingViewConstants.frameHeight)
            }
            VStack(alignment: .leading) {
                Picker("Initial posture", selection: initialPostureSelection) {
                    Text("Sit").tag("sit")
                    Text("Stand").tag("stand")
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 120, height: SettingViewConstants.frameHeight)
                LaunchAtLogin.Toggle()
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Pause at launch", isOn: $isPausingAtLaunch)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Pause on sleep", isOn: $isPausingOnSleep)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Pause & unpause automatically", isOn: $isPausingWithScreenLock)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Pause & unpause automatically", isOn: $isPausingWithExternalDisplayConnection)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Pause after timer expires", isOn: $isPausingAtEndOfMovement)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Show countdown in menu bar", isOn: $isShowingCountdownInMenuBar)
                    .frame(height: SettingViewConstants.frameHeight)
                Toggle("Always show controls", isOn: $isAlwaysShowingAdjustmentControls)
                    .frame(height: SettingViewConstants.frameHeight)
                DurationPickerView(durationSeconds: $sitDurationSeconds)
                    .frame(height: SettingViewConstants.frameHeight)
                DurationPickerView(durationSeconds: $standDurationSeconds)
                    .frame(height: SettingViewConstants.frameHeight)
            }
        }
    }
}

struct GeneralSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        GeneralSettingsView()
    }
}
