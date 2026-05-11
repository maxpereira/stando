//
//  ProgressView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct ProgressView: View {
    @AppStorage(SettingConstants.isAlwaysShowingAdjustmentControls) private var isAlwaysShowingAdjustmentControls = false
    @EnvironmentObject private var movementModel: MovementModel
    @State private var isShowingAdjustmentControls = false

    private let negativeAdjustments = [-600, -300, -60]
    private let positiveAdjustments = [60, 300, 600]

    private var remainingProgress: Double {
        let displayDurationSeconds = max(movementModel.progressDisplayDurationSeconds, 1)
        let rawProgress = Double(movementModel.remainingDurationSeconds) / Double(displayDurationSeconds)

        return min(max(rawProgress, 0), 1)
    }

    private func adjustmentLabel(for adjustmentSeconds: Int) -> String {
        let minutes = abs(adjustmentSeconds) / 60
        let prefix = adjustmentSeconds < 0 ? "-" : "+"

        return "\(prefix)\(minutes)m"
    }

    private var areAdjustmentControlsVisible: Bool {
        isAlwaysShowingAdjustmentControls || isShowingAdjustmentControls
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                ProgressBarView(progress: remainingProgress)
                    .frame(width: DimensionConstants.screenWidth, height: DimensionConstants.screenWidth)

                CountdownView(isShowingAdjustmentControls: $isShowingAdjustmentControls)
            }

            if areAdjustmentControlsVisible {
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        ForEach(negativeAdjustments, id: \.self) { adjustmentSeconds in
                            adjustmentButton(for: adjustmentSeconds)
                        }
                    }

                    HStack(spacing: 6) {
                        ForEach(positiveAdjustments, id: \.self) { adjustmentSeconds in
                            adjustmentButton(for: adjustmentSeconds)
                        }
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 2)
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity.combined(with: .scale(scale: 0.96, anchor: .top))
                    )
                )
            }
        }
    }

    @ViewBuilder
    private func adjustmentButton(for adjustmentSeconds: Int) -> some View {
        Button(adjustmentLabel(for: adjustmentSeconds)) {
            withAnimation(.easeOut(duration: 0.18)) {
                movementModel.adjustRemainingTime(by: adjustmentSeconds)
            }
        }
        .buttonStyle(AdjustmentChipButtonStyle())
    }
}

private struct AdjustmentChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .foregroundColor(.primary)
            .frame(minWidth: 48)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.primary.opacity(configuration.isPressed ? 0.16 : 0.08))
            )
            .overlay(
                Capsule()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct ProgressView_Previews: PreviewProvider {
    static var previews: some View {
        let userDefaults: UserDefaults = {
            let defaults = UserDefaults()

            defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)

            return defaults
        }()

        ProgressView()
            .environmentObject(MovementModel(posture: Posture.sitting, durationSeconds: 123))
            .defaultAppStorage(userDefaults)
    }
}
