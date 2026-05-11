//
//  MetricsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct SessionView: View {
    @EnvironmentObject private var movementModel: MovementModel
    @AppStorage(SettingConstants.isShowingCalories) private var isShowingCalories = true
    @AppStorage(SettingConstants.weightValue) private var weightValue = 70.0
    @AppStorage(SettingConstants.weightUnit) private var weightUnit = "kg"

    private let sittingMET = 1.3
    private let standingMET = 1.8

    func formatDurationHours(durationSeconds: Int) -> String {
        let hours = Double(durationSeconds) / 3600

        return String(format: "%.2f", hours)
    }

    func weightInKilograms() -> Double {
        let sanitizedWeight = max(weightValue, 0)

        if weightUnit == "lbs" {
            return sanitizedWeight * 0.45359237
        }

        return sanitizedWeight
    }

    func calculateCaloriesBurned() -> Double {
        let totalSitDurationHours = Double(movementModel.totalSitDurationSeconds) / 3600
        let totalStandDurationHours = Double(movementModel.totalStandDurationSeconds) / 3600
        let weightInKilograms = weightInKilograms()

        return (sittingMET * weightInKilograms * totalSitDurationHours) + (standingMET * weightInKilograms * totalStandDurationHours)
    }

    var body: some View {
        HStack(spacing: 0) {
            SessionMetricView(
                name: "Sitting",
                value: "\(formatDurationHours(durationSeconds: movementModel.totalSitDurationSeconds)) h"
            )
            .frame(minWidth: 70)

            Divider()
                .frame(height: 30)

            SessionMetricView(
                name: "Standing",
                value: "\(formatDurationHours(durationSeconds: movementModel.totalStandDurationSeconds)) h"
            )
            .frame(minWidth: 70)

            if isShowingCalories {
                Divider()
                    .frame(height: 30)

                SessionMetricView(
                    name: "Calories",
                    value: String(format: "%.2f", calculateCaloriesBurned())
                )
                .frame(minWidth: 70)
            }
        }
    }
}

struct SessionView_Previews: PreviewProvider {
    static var previews: some View {
        let userDefaults: UserDefaults = {
            let defaults = UserDefaults()

            defaults.set(true, forKey: SettingConstants.isPausingAtLaunch)

            return defaults
        }()

        SessionView()
            .environmentObject(MovementModel(
                posture: Posture.sitting,
                durationSeconds: 123,
                totalSitDurationSeconds: 123,
                totalStandDurationSeconds: 123
            ))
            .defaultAppStorage(userDefaults)
    }
}
