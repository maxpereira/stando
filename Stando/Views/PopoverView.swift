//
//  PopoverView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import SettingsAccess

struct PopoverView: View {
    @EnvironmentObject private var movementModel: MovementModel

    var body: some View {
        VStack(spacing: 24) {
            ControlsView()
            ProgressView()
            SessionView()
            HeaderView()
        }
        .frame(width: DimensionConstants.screenWidth)
        .padding(24)
        .openSettingsAccess()
    }
}

struct PopoverView_Previews: PreviewProvider {
    static var previews: some View {
        let userDefaults: UserDefaults = {
            let defaults = UserDefaults()

            defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)

            return defaults
        }()

        PopoverView()
            .environmentObject(MovementModel(posture: Posture.sitting, durationSeconds: 123))
            .defaultAppStorage(userDefaults)
    }
}
