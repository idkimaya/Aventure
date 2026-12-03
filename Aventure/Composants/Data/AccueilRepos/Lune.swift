//
//  Lune.swift
//  Aventure
//
//  La photo de la lune, au centre de l'écran de repos.
//  Ses bords s'effacent en douceur dans le fond : on ne voit pas de cadre.
//

import SwiftUI

struct Lune: View {
    var body: some View {
        Image("Lune")
            .resizable()
            .scaledToFill()
            .frame(width: 240, height: 240)
            // Masque rond : net au centre, transparent sur les bords
            .mask(
                RadialGradient(colors: [.black, .black, .clear],
                               center: .center,
                               startRadius: 0,
                               endRadius: 120)
            )
            .accessibilityHidden(true)
    }
}

#Preview {
    Lune()
        .padding()
        .background(.fondGlitch)
}
