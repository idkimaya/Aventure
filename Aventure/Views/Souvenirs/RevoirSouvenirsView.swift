//
//  RevoirSouvenirsView.swift
//  Aventure
//
//  L'écran « Carnet de souvenirs » : les souvenirs en grandes cartes,
//  qu'on fait défiler avec le doigt, une par une (comme les Souvenirs de l'app Photos).
//  Toucher une carte ouvre le souvenir pour le lire ou le compléter.
//  Remplace la carte (CarnetView), mise de côté.
//

import SwiftUI
import SwiftData

struct RevoirSouvenirsView: View {
    // Les souvenirs enregistrés, du plus récent au plus ancien
    @Query(sort: \Souvenir.date, order: .reverse) private var souvenirs: [Souvenir]

    // Le souvenir affiché en ce moment (sert au compteur « 2 / 5 »)
    @State private var souvenirVisible: PersistentIdentifier?

    // Pour fermer l'écran
    @Environment(\.dismiss) private var fermer

    // Numéro de la carte affichée (1 pour la première)
    var numero: Int {
        let position = souvenirs.firstIndex { $0.id == souvenirVisible } ?? 0
        return position + 1
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                // Le titre, et le bouton pour fermer
                HStack {
                    TitreGlitch(texte: "Carnet de souvenirs")
                    Spacer()
                    Button {
                        fermer()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.8))
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.1), in: Circle())
                    }
                    .accessibilityLabel("Fermer")
                }
                .padding(.horizontal, 32)

                // Les cartes, qu'on fait glisser de gauche à droite
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(souvenirs) { souvenir in
                            NavigationLink {
                                CompleterSouvenirView(souvenir: souvenir)
                            } label: {
                                CarteSouvenir(souvenir: souvenir)
                            }
                            .buttonStyle(.plain)
                            // Une carte = toute la largeur (moins les marges)…
                            .containerRelativeFrame(.horizontal)
                            // …et toute la hauteur qui reste entre le titre et le compteur
                            .frame(maxHeight: .infinity)
                            // Les cartes à côté sont un peu plus petites et sombres
                            .scrollTransition { carte, phase in
                                carte
                                    .scaleEffect(phase.isIdentity ? 1 : 0.92)
                                    .opacity(phase.isIdentity ? 1 : 0.5)
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                // La carte s'arrête toujours bien au centre
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $souvenirVisible)
                .scrollIndicators(.hidden)
                .contentMargins(.horizontal, 32)

                // Le compteur, discret, en police « code » (comme le reste de la DA)
                Text("\(numero) / \(souvenirs.count)")
                    .font(.system(.footnote, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 24)
            // Place laissée en bas pour la tab bar (environ sa hauteur), comme sur l'écran de repos.
            // Si la tab bar est une TabView classique, iOS laisse déjà cette place : remettre 24.
            .padding(.bottom, 100)
            .background {
                ZStack {
                    Color.fondGlitch.ignoresSafeArea()
                    BandesGlitch()
                }
            }
            // Pas de barre en haut sur cet écran (le titre et le bouton suffisent)
            .toolbar(.hidden, for: .navigationBar)
        }
        .environment(\.colorScheme, .dark)
    }
}

#Preview {
    RevoirSouvenirsView()
        .modelContainer(Souvenir.apercu)
}
