//
//  ChoisirSouvenirView.swift
//  Aventure
//
//  La liste des souvenirs, pour choisir celui qu'on veut compléter.
//  S'ouvre depuis le bouton « Compléter un souvenir » de l'écran de repos.
//

import SwiftUI
import SwiftData

struct ChoisirSouvenirView: View {
    // Les souvenirs enregistrés, du plus récent au plus ancien
    @Query(sort: \Souvenir.date, order: .reverse) private var souvenirs: [Souvenir]

    // Pour fermer la liste
    @Environment(\.dismiss) private var fermer

    var body: some View {
        NavigationStack {
            List(souvenirs) { souvenir in
                NavigationLink {
                    // On vient ici pour écrire : le souvenir s'ouvre directement en modification
                    CompleterSouvenirView(souvenir: souvenir, modifierDesLeDebut: true)
                } label: {
                    HStack(spacing: 12) {
                        souvenir.image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(souvenir.titre)
                                .foregroundStyle(.white)
                            Text("\(souvenir.ville) · \(souvenir.dateTexte)")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }
                }
                .listRowBackground(Color.carteGlitch)
            }
            .scrollContentBackground(.hidden)
            .background(.fondGlitch)
            .navigationTitle("Compléter un souvenir")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { fermer() }
                }
            }
        }
        .environment(\.colorScheme, .dark)
    }
}

#Preview {
    ChoisirSouvenirView()
        .modelContainer(Souvenir.apercu)
}
