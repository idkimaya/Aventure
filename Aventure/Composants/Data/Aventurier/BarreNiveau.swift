//
//  BarreNiveau.swift
//  Aventure
//
//  La carte « Niveau 1 · Guerrier débutant — 3 aventures » avec la barre d'expérience.
//  Utilisée sur la page Quête du jour ET sur la page Recrue (ProgressionView) :
//  un seul composant, donc les deux sont toujours identiques.
//
//  Elle est dynamique : elle lit le profil Aventurier enregistré dans SwiftData.
//  Quand une quête est validée (BienJoueView), la progression monte de 0,5
//  et la barre se met à jour toute seule.
//

import SwiftUI
import SwiftData

struct BarreNiveau: View {
    // Le profil de l'utilisateur (enregistré dans SwiftData)
    let aventurier: Aventurier

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Niveau \(aventurier.niveau) · \(aventurier.rang)")
                    .foregroundStyle(.white)
                Spacer()
                Text("\(aventurier.aventures) \(aventurier.aventures > 1 ? "quêtes" : "quête")")
                    .foregroundStyle(.menthe)
            }
            .font(.subheadline)

            // progression va de 0 (début du niveau) à 1 (niveau suivant)
            ProgressView(value: aventurier.progression)
                .tint(.menthe)
        }
        .padding(14)
        .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    // Une base en mémoire avec le profil d'exemple, juste pour l'aperçu
    let base = try! ModelContainer(for: Aventurier.self,
                                   configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let exemple = Aventurier.exemple()
    base.mainContext.insert(exemple)
    return BarreNiveau(aventurier: exemple)
        .padding()
        .background(.fondGlitch)
        .modelContainer(base)
}
