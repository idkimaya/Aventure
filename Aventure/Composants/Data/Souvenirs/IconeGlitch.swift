//
//  IconeGlitch.swift
//  Aventure
//
//  Une icône (SF Symbol) avec l'effet « glitch » de la DA, comme TitreGlitch :
//  une copie rose (bug) décalée à gauche, une copie menthe décalée à droite,
//  et l'icône blanche par-dessus.
//

import SwiftUI

struct IconeGlitch: View {
    let icone: String
    var taille: CGFloat = 30

    var body: some View {
        ZStack {
            // Les deux copies de couleur, un peu décalées
            Image(systemName: icone)
                .foregroundStyle(.bug)
                .offset(x: -2, y: 1)
            Image(systemName: icone)
                .foregroundStyle(.menthe)
                .offset(x: 2, y: -1)
            // L'icône nette, par-dessus
            Image(systemName: icone)
                .foregroundStyle(.white)
        }
        .font(.system(size: taille, weight: .bold))
        // Décoratif : VoiceOver l'ignore
        .accessibilityHidden(true)
    }
}

#Preview {
    IconeGlitch(icone: "shield")
        .padding()
        .background(.fondGlitch)
}
