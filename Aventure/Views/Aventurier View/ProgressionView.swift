//
//  ProgressionView.swift
//  Aventure
//
//  Created by Apprenant 109 on 07/12/2026.
//

import SwiftUI

struct ProgressionView: View {
    @State private var afficheBadge = false

    let titres = [
        "Guerrier débutant",
        "Guerrier confirmé",
        "Éclaireur",
        "Pisteur",
        "Explorateur",
        "Baroudeur",
        "Vétéran",
        "Héros",
        "Champion",
        "Légende"
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 20) {
                // Le bouclier en glitch (comme l'image du badge)
                IconeGlitch(icone: "shield")
                    .frame(width: 80, height: 80)
                    .background(Color.carteGlitch, in: Circle())
                    .overlay(Circle().stroke(Color.menthe, lineWidth: 2))

                VStack(alignment: .leading) {
                    // Le titre en glitch (même style que « Carnet de souvenirs »)
                    TitreGlitch(texte: "Recrue")
                    Text("Niveau 1")
                        .font(.subheadline)
                        .foregroundStyle(Color.menthe)
                }
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("Il reste deux quêtes pour passer au niveau supérieur")
                    .font(.headline)
                ProgressView(value: 0.5)
                    .tint(Color.menthe)
            }
            .padding()
            .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 20))

            Text("Tes récompenses")
                .font(.headline)

            ScrollView {
                VStack(spacing: 24) {
                    Button {
                        afficheBadge = true
                    } label: {
                        RecompenseCarteView(niveau: 1, titre: titres[0], sousTitre: "Touche pour télécharger l'image", debloque: true)
                    }
                    .buttonStyle(.plain)

                    ForEach(2...10, id: \.self) { niveau in
                        RecompenseCarteView(niveau: niveau, titre: titres[niveau - 1], sousTitre: "Débloqué dans \((niveau - 1) * 2) quêtes", debloque: false)
                    }
                }
                .padding(1)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal)
        // Fond sombre + quelques bandes de couleur glitch (décoratives)
        .background {
            ZStack {
                Color.fondGlitch.ignoresSafeArea()
                BandesGlitch()
            }
        }
        .sheet(isPresented: $afficheBadge) {
            Image("badgeNiveau1")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.fondGlitch)
        }
    }
}

#Preview {
    ProgressionView()
}
