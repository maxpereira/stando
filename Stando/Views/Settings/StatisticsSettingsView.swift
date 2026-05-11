//
//  StatisticsSettingsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct StatisticsSettingsView: View {
    @EnvironmentObject private var movementModel: MovementModel

    @AppStorage(SettingConstants.isShowingCalories) private var isShowingCalories = true
    @AppStorage(SettingConstants.isResettingActivityCountersDaily) private var isResettingActivityCountersDaily = false
    @AppStorage(SettingConstants.weightValue) private var weightValue = 70.0
    @AppStorage(SettingConstants.weightUnit) private var weightUnit = "kg"
    @AppStorage(SettingConstants.allTimeTotalSitDurationSeconds) private var allTimeTotalSitDurationSeconds = 0
    @AppStorage(SettingConstants.allTimeTotalStandDurationSeconds) private var allTimeTotalStandDurationSeconds = 0

    private let sittingMET = 1.3
    private let standingMET = 1.8
    private let rowHeight = SettingViewConstants.frameHeight

    private func formatDurationHours(_ durationSeconds: Int) -> String {
        String(format: "%.2f h", Double(durationSeconds) / 3600)
    }

    private func weightInKilograms() -> Double {
        let sanitizedWeight = max(weightValue, 0)

        if weightUnit == "lbs" {
            return sanitizedWeight * 0.45359237
        }

        return sanitizedWeight
    }

    private func calculateCaloriesBurned(sitDurationSeconds: Int, standDurationSeconds: Int) -> Double {
        let weightInKilograms = weightInKilograms()
        let sitDurationHours = Double(sitDurationSeconds) / 3600
        let standDurationHours = Double(standDurationSeconds) / 3600

        return (sittingMET * weightInKilograms * sitDurationHours) + (standingMET * weightInKilograms * standDurationHours)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 10) {
                GridRow {
                    Text("Calories")
                        .frame(height: rowHeight)
                    Toggle("Show calories burned", isOn: $isShowingCalories)
                        .labelsHidden()
                        .frame(height: rowHeight)
                    Text(isShowingCalories ? "Shown in the menu" : "Hidden from the menu")
                        .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                        .foregroundColor(.secondary)
                }

                GridRow {
                    Text("Weight")
                        .frame(height: rowHeight)
                    HStack(spacing: 8) {
                        TextField("Weight", value: $weightValue, format: .number.precision(.fractionLength(0 ... 1)))
                            .frame(width: 72)

                        Picker("Weight Unit", selection: $weightUnit) {
                            Text("kg").tag("kg")
                            Text("lbs").tag("lbs")
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 110)
                    }
                    .frame(height: rowHeight)
                    Text("Used for calorie estimates")
                        .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                        .foregroundColor(.secondary)
                }

                GridRow {
                    Text("Daily reset")
                        .frame(height: rowHeight)
                    Toggle("Reset activity counters every day", isOn: $isResettingActivityCountersDaily)
                        .labelsHidden()
                        .frame(height: rowHeight)
                    Text(isResettingActivityCountersDaily ? "Current Totals reset each day" : "Current Totals do not reset automatically")
                        .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                        .foregroundColor(.secondary)
                }

                GridRow {
                    Text("Current clear")
                        .frame(height: rowHeight)
                    Button("Clear Current Totals") {
                        movementModel.clearActivityCounters()
                    }
                    .frame(height: rowHeight)
                    Text("All-time Totals stay untouched")
                        .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                        .foregroundColor(.secondary)
                }

                GridRow {
                    Text("All-time clear")
                        .frame(height: rowHeight)
                    Button("Clear All-Time Totals") {
                        movementModel.clearAllTimeTotals()
                    }
                    .frame(height: rowHeight)
                    Text("Current Totals stay untouched")
                        .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                        .foregroundColor(.secondary)
                }
            }

            Divider()

            HStack(alignment: .top, spacing: 24) {
                statisticsSection(
                    title: "Current Totals",
                    sitDurationSeconds: movementModel.totalSitDurationSeconds,
                    standDurationSeconds: movementModel.totalStandDurationSeconds
                )

                statisticsSection(
                    title: "All-Time Totals",
                    sitDurationSeconds: allTimeTotalSitDurationSeconds,
                    standDurationSeconds: allTimeTotalStandDurationSeconds
                )
            }
        }
    }

    @ViewBuilder
    private func statisticsSection(title: String, sitDurationSeconds: Int, standDurationSeconds: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)

            statisticRow(name: "Sitting", value: formatDurationHours(sitDurationSeconds))
            statisticRow(name: "Standing", value: formatDurationHours(standDurationSeconds))

            if isShowingCalories {
                statisticRow(
                    name: "Calories",
                    value: String(format: "%.2f", calculateCaloriesBurned(sitDurationSeconds: sitDurationSeconds, standDurationSeconds: standDurationSeconds))
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func statisticRow(name: String, value: String) -> some View {
        HStack {
            Text(name)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .monospacedDigit()
        }
    }
}

struct StatisticsSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        StatisticsSettingsView()
            .environmentObject(MovementModel())
            .frame(width: 560)
            .padding()
    }
}
