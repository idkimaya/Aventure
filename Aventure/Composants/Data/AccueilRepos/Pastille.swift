//
//  Pastille.swift
//  Aventure
//
//  Une petite info pratique dans une capsule.
//  Ex. « 3 / 3 quêtes », « Retour demain 9 h ».
//  L'icône est facultative : sans icône, seul le texte s'affiche.
//

import SwiftUI

struct Pastille2: View {
    var icone: String = ""    // nom d'un SF Symbol (facultatif)
    let texte: String

    var body: some View {
        Group {
            if icone.isEmpty {
                Text(texte)
            } else {
                Label(texte, systemImage: icone)
            }
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(.menthe)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.menthe.opacity(0.12), in: Capsule())
    }
}

#Preview {
    HStack {
        Pastille2(texte: "3 / 3 quêtes")
        Pastille2(icone: "clock", texte: "Retour demain 9 h")
    }
    .padding()
    .background(.fondGlitch)
}
