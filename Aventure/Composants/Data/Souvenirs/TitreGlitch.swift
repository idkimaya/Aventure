//
//  TitreGlitch.swift
//  Aventure
//
//  Un titre avec l'effet « glitch » de la DA : le texte blanc,
//  avec une copie rose (bug) décalée à gauche et une copie menthe décalée à droite.
//

import SwiftUI

struct TitreGlitch: View {
    let texte: String
    var taille: CGFloat = 34
    // false pour un titre long (nom de quête, question…) : il passe à la ligne
    var surUneLigne = true

    var body: some View {
        ZStack {
            // Les deux copies de couleur, un peu décalées (c'est ça qui fait le glitch)
            Text(texte)
                .foregroundStyle(.bug)
                .offset(x: -2, y: 1)
            Text(texte)
                .foregroundStyle(.menthe)
                .offset(x: 2, y: -1)
            // Le texte lisible, par-dessus
            Text(texte)
                .foregroundStyle(.white)
        }
        .font(.system(size: taille, weight: .black))
        .multilineTextAlignment(.leading)
        // Sur une ligne : si le titre est trop long, il rapetisse un peu.
        // Sinon il passe à la ligne normalement.
        .lineLimit(surUneLigne ? 1 : nil)
        .minimumScaleFactor(surUneLigne ? 0.6 : 1)
        .fixedSize(horizontal: false, vertical: !surUneLigne)
        // VoiceOver ne lit le titre qu'une fois (et pas les 3 copies)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(texte)
    }
}

#Preview {
    TitreGlitch(texte: "Carnet de souvenirs")
        .padding()
        .background(.fondGlitch)
}
