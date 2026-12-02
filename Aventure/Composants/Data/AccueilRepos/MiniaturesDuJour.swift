//
//  MiniaturesDuJour.swift
//  Aventure
//
//  Les photos des souvenirs du jour, empilées comme dans l'app Photos.
//

import SwiftUI

struct MiniaturesDuJour: View {
    let photos: [String]

    var body: some View {
        HStack(spacing: -18) {
            ForEach(photos, id: \.self) { photo in
                Image(photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 38, height: 38)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white, lineWidth: 2))
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    MiniaturesDuJour(photos: ["photoBoulangerie", "photoBanc", "photoChat"])
        .padding()
        .background(.carteGlitch)
}
