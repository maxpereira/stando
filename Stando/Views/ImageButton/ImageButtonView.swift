//
//  SymbolButtonView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct ImageButtonView: View {
    let imageName: String
    let backgroundColor: Color
    let foregroundColor: Color
    let action: () -> Void

    init(
        imageName: String,
        backgroundColor: Color,
        foregroundColor: Color,
        action: @escaping () -> Void
    ) {
        self.imageName = imageName
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: imageName)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(backgroundColor)
                .foregroundColor(foregroundColor)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

struct ImageButtonView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ImageButtonView(
                imageName: "figure.stand",
                backgroundColor: Color.accentColor,
                foregroundColor: Color.primary
            ) {
                print("Button clicked")
            }
            ImageButtonView(
                imageName: "figure.stand",
                backgroundColor: Color.indigo,
                foregroundColor: Color.primary
            ) {
                print("Button clicked")
            }
        }
    }
}
