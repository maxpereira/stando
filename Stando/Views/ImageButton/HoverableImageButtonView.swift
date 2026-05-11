//
//  HoverableSymbolButtonView.swift
//  Stando
//
//  Originally created by maxwowo.
//  Additional features added by Max Pereira.
//

import SwiftUI

struct HoverableImageButtonView: View {
    let imageName: String
    let action: () -> Void

    init(
        imageName: String,
        action: @escaping () -> Void
    ) {
        self.imageName = imageName
        self.action = action
    }

    @State private var isHovered = false

    var body: some View {
        ImageButtonView(
            imageName: imageName,
            backgroundColor: isHovered ? Color.primary.opacity(0.1) : Color.clear,
            foregroundColor: Color.primary,
            action: action
        )
        .onHover { hovering in
            self.isHovered = hovering
        }
    }
}

struct HoverableImageButtonView_Previews: PreviewProvider {
    static var previews: some View {
        HoverableImageButtonView(imageName: "figure.stand") {
            print("Button clicked")
        }
    }
}
