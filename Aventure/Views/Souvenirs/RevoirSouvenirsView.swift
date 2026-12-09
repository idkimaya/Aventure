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
    // La tab bar : l'onglet courant et l'identité d'animation partagée.
    // Les deux valent nil quand l'écran est ouvert en feuille (depuis l'écran repos) :
    // dans ce cas il n'y a pas de barre, la feuille couvre tout.
    var onglet: Binding<Onglet>? = nil
    var espaceSelection: Namespace.ID? = nil

    // Les souvenirs enregistrés, du plus récent au plus ancien
    @Query(sort: \Souvenir.date, order: .reverse) private var souvenirs: [Souvenir]

    // Le souvenir affiché en ce moment (sert au compteur « 2 / 5 »)
    @State private var souvenirVisible: PersistentIdentifier?

    // Numéro de la carte affichée (1 pour la première)
    var numero: Int {
        let position = souvenirs.firstIndex { $0.id == souvenirVisible } ?? 0
        return position + 1
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                // Le titre (pas de bouton fermer : c'est un onglet,
                // et depuis l'écran de repos on ferme en glissant vers le bas)
                TitreGlitch(texte: "Carnet de souvenirs")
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
            // La place du bas est fournie par le safeAreaInset de la barre.
            .background {
                ZStack {
                    Color.fondGlitch.ignoresSafeArea()
                    BandesGlitch()
                }
            }
            // Pas de barre en haut sur cet écran (le titre et le bouton suffisent)
            .toolbar(.hidden, for: .navigationBar)
            // Barre posée sur la page d'accueil du parcours seulement : dans le
            // NavigationStack, donc absente des écrans poussés par-dessus.
            // En feuille (onglet nil), il n'y a pas de barre du tout.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let onglet, let espaceSelection {
                    TabBarView(ongletChoisi: onglet, espaceSelection: espaceSelection)
                }
            }
        }
        .environment(\.colorScheme, .dark)
    }
}

#Preview {
    @Previewable @State var onglet: Onglet = .carnet
    @Previewable @Namespace var espace

    RevoirSouvenirsView(onglet: $onglet, espaceSelection: espace)
        .modelContainer(Souvenir.apercu)
}
