//
//  HeaderView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI
import SettingsAccess

struct HeaderView: View {
    @Environment(\.openSettings) private var openSettingsAction: OpenSettingsAccessAction

    var body: some View {
        ZStack {
            Text("Stando")
                .font(.largeTitle)
                .bold()
                .foregroundStyle(.gray)

            HStack {
                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "xmark.circle")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .help("Quit")

                Spacer()

                Button {
                    NSApplication.shared.activate(ignoringOtherApps: true)
                    try? openSettingsAction()
                } label: {
                    Image(systemName: "gearshape")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .help("Settings")
            }
        }
    }
}

struct HeaderView_Previews: PreviewProvider {
    static var previews: some View {
        HeaderView()
    }
}
