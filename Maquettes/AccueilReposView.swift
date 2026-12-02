//
//  AccueilReposView.swift
//  Aventure
//
//  Maquette de l'écran « Accueil en repos » (visuel seulement, aucune logique).
//  But : faire comprendre que le cerveau a besoin d'une pause,
//  et proposer deux choix : revoir ses souvenirs ou écrire dans un souvenir.
//  La lune vient du court-métrage (plan 31 : « l'app affiche la lune », centrée).
//
//  Ce fichier est en dehors du dossier Aventure/ : il n'est pas compilé avec l'app.
//  Pour l'utiliser, glisse-le dans Aventure/Views/.
//  La tab bar n'est pas incluse (gérée par une autre personne de l'équipe).
//

import SwiftUI

struct AccueilReposView: View {
    // Les photos des 3 souvenirs du jour (écrites en dur pour la maquette)
    let photosDuJour = ["photoBoulangerie", "photoBanc", "photoChat"]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // La lune et le message, au centre
            VStack(spacing: 32) {
                Lune()

                VStack(spacing: 12) {
                    Text("Ton cerveau a besoin\nd’une pause.")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)

                    // Pourquoi : la règle du 80 / 20 (diapo « notre contexte »)
                    Text("Il aime la nouveauté, mais il a aussi besoin de repères stables : ton sommeil, ton cadre de vie, tes habitudes. Ils apaisent ton système nerveux, qui n’est plus en alerte. Tes quêtes reviennent demain.")
                        .foregroundStyle(.white.opacity(0.6))
                }
                .multilineTextAlignment(.center)
            }

            Spacer()

            // Les deux choix, en bas (près du pouce)
            VStack(spacing: 0) {
                LigneChoix(titre: "Revoir mes souvenirs") {
                    MiniaturesDuJour(photos: photosDuJour)
                }
                Divider()
                    .overlay(.white.opacity(0.1))
                    .padding(.leading, 16)
                LigneChoix(titre: "Écrire dans un souvenir") {
                    Image(systemName: "square.and.pencil")
                        .font(.subheadline)
                        .foregroundStyle(.menthe)
                        .frame(width: 38, height: 38)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                }
            }
            .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(.fondGlitch)
    }
}

// La lune avec un halo doux
private struct Lune: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(.menthe.opacity(0.05))
                .frame(width: 200, height: 200)
            Circle()
                .fill(.menthe.opacity(0.08))
                .frame(width: 140, height: 140)
            Image(systemName: "moon.fill")
                .font(.system(size: 64))
                .foregroundStyle(.menthe)
        }
        .accessibilityHidden(true)
    }
}

// Les photos des souvenirs du jour, empilées comme dans l'app Photos
private struct MiniaturesDuJour: View {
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

// Une ligne de choix : un visuel à gauche, le titre, une flèche
private struct LigneChoix<Visuel: View>: View {
    let titre: String
    @ViewBuilder let visuel: Visuel

    var body: some View {
        HStack(spacing: 16) {
            visuel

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
    AccueilReposView()
}
