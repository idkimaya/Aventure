//
//  NiveauSuperieurView.swift
//  Aventure
//
//  L'écran « Bien joué ! » qui s'ouvre à CHAQUE nouveau niveau :
//  le nombre d'aventures, la barre pleine (2 / 2 aventures), et la récompense du niveau.
//
//  Pour l'instant, il est branché seulement sur la page Recrue (ProgressionView),
//  avec le bouton de test « +1 quête ». Il n'est PAS encore branché aux vraies
//  quêtes (BienJoueView) : on le fera plus tard.
//

import SwiftUI

struct NiveauSuperieurView: View {
    // Le niveau qu'on vient d'atteindre (ex : 4)
    let niveau: Int

    // Le nombre total d'aventures (quêtes validées) de l'utilisateur
    let aventures: Int

    // Pour fermer l'écran
    @Environment(\.dismiss) private var fermer

    // true = on montre l'image du badge en grand
    @State private var montrerBadge = false

    // Le titre de la récompense (ex : « Pisteur »)
    var titre: String { Aventurier.titre(pourNiveau: niveau) }

    // Après le niveau 10, on garde le badge du niveau 10 (« Légende »)
    var numeroImage: Int { min(niveau, Aventurier.titres.count) }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Le logo du badge gagné, dans un cercle menthe
            Image("logoNiveau\(numeroImage)")
                .resizable()
                .scaledToFill()
                .frame(width: 150, height: 150)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.menthe, lineWidth: 2))
                .accessibilityHidden(true)

            Text("Bien joué !")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .padding(.top, 28)

            Text("Ton moment est gardé dans ton carnet.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 6)

            // « 20 aventures » : toutes les quêtes validées depuis le début
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(aventures)")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundStyle(.menthe)
                Text(aventures > 1 ? "aventures" : "aventure")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.top, 24)

            carteNiveau
                .padding(.top, 24)

            Spacer()

            boutons
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.fondGlitch.ignoresSafeArea())
        // L'image du badge en grand (comme sur la page Recrue)
        .sheet(isPresented: $montrerBadge) {
            Image("badgeNiveau\(numeroImage)")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.fondGlitch)
        }
    }

    // La carte « Niveau 4 atteint ! » avec la barre pleine
    var carteNiveau: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Niveau \(niveau) atteint !")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Spacer()
                // Les aventures du niveau : il en faut 2 pour passer un niveau,
                // donc « 2 / 2 aventures » = la barre est pleine
                Text("\(Aventurier.quetesParNiveau) / \(Aventurier.quetesParNiveau) aventures")
                    .font(.subheadline)
                    .foregroundStyle(.menthe)
            }

            // La barre est pleine : on vient de finir le niveau
            ProgressView(value: 1)
                .tint(.menthe)

            Text("Ta récompense « \(titre) » est prête.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(16)
        .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
    }

    var boutons: some View {
        VStack(spacing: 12) {
            // Ouvre l'image du badge en grand
            Button {
                montrerBadge = true
            } label: {
                Text("Télécharger ma récompense")
                    .font(.headline)
                    .foregroundStyle(Color.fondGlitch)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.menthe, in: Capsule())
            }

            // Ferme l'écran
            Button {
                fermer()
            } label: {
                Text("Retour aux quêtes")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(Capsule().stroke(.white.opacity(0.8)))
            }
        }
    }
}

#Preview {
    NiveauSuperieurView(niveau: 4, aventures: 7)
}
