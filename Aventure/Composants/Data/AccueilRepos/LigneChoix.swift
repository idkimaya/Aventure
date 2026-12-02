//
//  LigneChoix.swift
//  Aventure
//
//  Une ligne de choix : une image à gauche, le titre, une flèche.
//  À gauche : les photos si on en donne, sinon l'icône.
//

import SwiftUI

struct LigneChoix: View {
    let titre: String
    var icone: String = ""        // nom d'un SF Symbol, ex. "square.and.pencil"
    var photos: [String] = []     // noms d'images dans Assets

    var body: some View {
        HStack(spacing: 16) {
            if photos.isEmpty {
                Image(systemName: icone)
                    .font(.subheadline)
                    .foregroundStyle(.menthe)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            } else {
                MiniaturesDuJour(photos: photos)
            }

            Text(titre)
                .foregroundStyle(.white)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(16)
    }
}

#Preview {
    VStack {
        LigneChoix(titre: "Revoir mes souvenirs", photos: ["photoBoulangerie", "photoBanc", "photoChat"])
        LigneChoix(titre: "Écrire dans un souvenir", icone: "square.and.pencil")
    }
    .background(.carteGlitch)
}
