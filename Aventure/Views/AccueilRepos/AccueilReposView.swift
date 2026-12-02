//
//  AccueilReposView.swift
//  Aventure
//
//  Écran « Accueil en repos », affiché après la 3e quête du jour.
//  But : faire comprendre que le cerveau a besoin d'une pause,
//  et proposer deux choix : revoir ses souvenirs ou écrire dans un souvenir.
//  La lune vient du court-métrage (plan 31 : « l'app affiche la lune », centrée).
//  La tab bar n'est pas incluse (gérée par une autre personne de l'équipe).
//

import SwiftUI

struct AccueilReposView: View {
    // Les photos des 3 souvenirs du jour (écrites en dur pour l'instant)
    let photosDuJour = ["photoBoulangerie", "photoBanc", "photoChat"]

    // true = la carte des souvenirs est affichée
    @State private var montrerCarte = false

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
                    Text("Il aime la nouveauté, mais il a aussi besoin de repères stables : ton sommeil, ton cadre de vie, tes habitudes. Ils apaisent ton système nerveux, qui n’est plus en alerte.")
                        .foregroundStyle(.white.opacity(0.6))

                    // L'heure de retour des quêtes, en petit.
                    // ⚠️ Écrit en dur pour la maquette : à remplacer par un COMPTE À REBOURS
                    // (ex. « Nouvelles quêtes dans 14 h 20 »), calculé à partir d'autres variables :
                    //  - l'heure actuelle (Date.now), qui avance toute seule ;
                    //  - l'heure de déblocage des quêtes (le lendemain à 9 h) ;
                    //  - le nombre de quêtes faites aujourd'hui (l'écran de repos s'affiche après la 3e).
                    // Temps restant = heure de déblocage - heure actuelle.
                    // En SwiftUI : Text(timerInterval: .now...deblocage) ou une TimelineView.
                    Label("Nouvelles quêtes demain à 9 h", systemImage: "clock")
                        .font(.footnote)
                        .foregroundStyle(.menthe)
                        .padding(.top, 4)
                }
                .multilineTextAlignment(.center)
            }

            Spacer()

            // Les deux choix, en bas (près du pouce)
            VStack(spacing: 0) {
                // Ouvre la carte des souvenirs (CarnetView)
                Button {
                    montrerCarte = true
                } label: {
                    LigneChoix(titre: "Revoir mes souvenirs", photos: photosDuJour)
                }

                Divider()
                    .overlay(.white.opacity(0.1))
                    .padding(.leading, 16)

                // Ne fait rien pour l'instant
                Button {
                    // À faire : ouvrir un écran pour écrire dans un souvenir
                } label: {
                    LigneChoix(titre: "Écrire dans un souvenir", icone: "square.and.pencil")
                }
            }
            .buttonStyle(.plain)
            .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(.fondGlitch)
        // La carte s'ouvre par-dessus ; on la ferme en glissant vers le bas.
        // Quand la tab bar existera, on pourra plutôt basculer sur l'onglet « Carnet ».
        .sheet(isPresented: $montrerCarte) {
            CarnetView()
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    AccueilReposView()
}
