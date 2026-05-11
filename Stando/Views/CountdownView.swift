//
//  CountdownView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import AppKit

struct CountdownView: View {
    @AppStorage(SettingConstants.isAlwaysShowingAdjustmentControls) private var isAlwaysShowingAdjustmentControls = false
    @EnvironmentObject private var movementModel: MovementModel
    @Binding var isShowingAdjustmentControls: Bool
    @State private var isHoveringTimeButton = false

    private var postureIcon: String {
        movementModel.isSitting ? "figure.seated.side" : "figure.stand"
    }

    var body: some View {
        VStack(spacing: 4) {
            Button {
                guard !isAlwaysShowingAdjustmentControls else {
                    return
                }

                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                    isShowingAdjustmentControls.toggle()
                }
            } label: {
                Text(movementModel.formattedRemainingTime)
                    .font(.largeTitle)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .shadow(
                        color: isHoveringTimeButton ? Color.accentColor.opacity(0.28) : Color.clear,
                        radius: isHoveringTimeButton ? 10 : 0
                    )
                    .frame(minWidth: 110)
            }
            .buttonStyle(.plain)
            .help(
                isAlwaysShowingAdjustmentControls
                    ? "Time adjustments are always visible"
                    : (isShowingAdjustmentControls ? "Hide time adjustments" : "Adjust remaining time")
            )
            .onHover { isHovering in
                isHoveringTimeButton = isHovering

                guard !isAlwaysShowingAdjustmentControls else {
                    return
                }

                if isHovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
            }
            .onDisappear {
                guard isHoveringTimeButton, !isAlwaysShowingAdjustmentControls else {
                    return
                }

                isHoveringTimeButton = false
                NSCursor.pop()
            }

            Text("\(Image(systemName: postureIcon)) \(movementModel.isSitting ? "Sitting" : "Standing")")
                .foregroundColor(.secondary)
        }
    }
}

struct CountdownView_Previews: PreviewProvider {
    static var previews: some View {
        let userDefaults: UserDefaults = {
            let defaults = UserDefaults()

            defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)

            return defaults
        }()

        CountdownView(isShowingAdjustmentControls: .constant(false))
            .environmentObject(MovementModel(posture: Posture.sitting, durationSeconds: 123))
            .defaultAppStorage(userDefaults)
    }
}
