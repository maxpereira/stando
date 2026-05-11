//
//  ControlsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct ControlsView: View {
    @EnvironmentObject private var movementModel: MovementModel

    var body: some View {
        HStack(spacing: 12) {
            HoverableImageButtonView(imageName: movementModel.isPaused ? "play.fill" : "pause.fill") {
                movementModel.isPaused ? movementModel.resume() : movementModel.pause()
            }
            .help(movementModel.isPaused ? "Resume" : "Pause")

            ImageButtonView(
                imageName: movementModel.isSitting ? "figure.stand" : "figure.seated.side",
                backgroundColor: Color.accentColor,
                foregroundColor: Color("primaryButtonForeground")
            ) {
                movementModel.next(isPausing: movementModel.isPaused)
            }
            .help(movementModel.isSitting ? "Stand up" : "Sit down")

            HoverableImageButtonView(imageName: "arrow.counterclockwise") {
                movementModel.restart()
            }
            .help("Restart")
        }
    }
}

struct ControlsView_Previews: PreviewProvider {
    static var previews: some View {
        let userDefaults: UserDefaults = {
            let defaults = UserDefaults()

            defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)

            return defaults
        }()

        ControlsView()
            .environmentObject(MovementModel(posture: Posture.sitting, durationSeconds: 123))
            .defaultAppStorage(userDefaults)
    }
}
