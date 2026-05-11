//
//  DurationPickerView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct DurationPickerView: View {
    @Binding var durationSeconds: Int

    init(durationSeconds: Binding<Int>) {
        self._durationSeconds = durationSeconds
    }

    private func updateDuration(hours: Int? = nil, minutes: Int? = nil, seconds: Int? = nil) {
        let sanitizedHours = max(hours ?? (durationSeconds / 3600), 0)
        let sanitizedMinutes = min(max(minutes ?? ((durationSeconds % 3600) / 60), 0), 59)
        let sanitizedSeconds = min(max(seconds ?? (durationSeconds % 60), 0), 59)

        durationSeconds = (sanitizedHours * 3600) + (sanitizedMinutes * 60) + sanitizedSeconds
    }

    private var hoursBinding: Binding<Int> {
        Binding(
            get: { durationSeconds / 3600 },
            set: { updateDuration(hours: $0) }
        )
    }

    private var minutesBinding: Binding<Int> {
        Binding(
            get: { (durationSeconds % 3600) / 60 },
            set: { updateDuration(minutes: $0) }
        )
    }

    private var secondsBinding: Binding<Int> {
        Binding(
            get: { durationSeconds % 60 },
            set: { updateDuration(seconds: $0) }
        )
    }

    var body: some View {
        HStack(spacing: 6) {
            TextField("Hours", value: hoursBinding, format: .number)
                .frame(width: 44)
                .textFieldStyle(.roundedBorder)

            Text("hr")
                .frame(width: 16, alignment: .leading)
                .foregroundColor(.secondary)

            TextField("Minutes", value: minutesBinding, format: .number)
                .frame(width: 44)
                .textFieldStyle(.roundedBorder)

            Text("min")
                .frame(width: 24, alignment: .leading)
                .foregroundColor(.secondary)

            TextField("Seconds", value: secondsBinding, format: .number)
                .frame(width: 44)
                .textFieldStyle(.roundedBorder)

            Text("sec")
                .frame(width: 24, alignment: .leading)
                .foregroundColor(.secondary)
        }
    }
}

struct DurationPickerView_Previews: PreviewProvider {
    static var previews: some View {
        DurationPickerView(durationSeconds: .constant(1234))
    }
}
