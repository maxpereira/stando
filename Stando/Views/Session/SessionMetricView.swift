//
//  MetricView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct SessionMetricView: View {
    let name: String
    let value: String

    var body: some View {
        VStack {
            Text(name)
                .font(.caption)
                .foregroundColor(Color.primary.opacity(0.5))
            Text(value)
                .font(.title2)
        }
    }
}

struct SessionMetricView_Previews: PreviewProvider {
    static var previews: some View {
        SessionMetricView(name: "Calories", value: "195.5")
    }
}
