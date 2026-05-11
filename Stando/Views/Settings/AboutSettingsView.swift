//
//  AboutSettingsView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct AboutSettingsView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            Text("Stando")
                .font(.system(size: 36, weight: .bold))

            VStack(spacing: 10) {
                Text("Original project by Max Wo")
                    .foregroundColor(.secondary)

                Link("github.com/maxwowo/stando", destination: URL(string: "https://github.com/maxwowo/stando")!)

                Text("Improvements by Max Pereira")
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(32)
    }
}

struct AboutSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        AboutSettingsView()
            .frame(width: 500, height: 320)
    }
}
