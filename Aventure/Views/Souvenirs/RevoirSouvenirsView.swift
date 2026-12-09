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

                if souvenirs.isEmpty {
                    // Pas encore de souvenir : on explique comment en avoir un
                    // (avant : un compteur « 1 / 0 » tout seul au milieu)
                    carnetVide
                } else {
                    cartes
                }
            }
            .padding(.top, 24)
            // Place laissée en bas pour la tab bar (environ sa hauteur), comme sur l'écran de repos.
            // Si la tab bar est une TabView classique, iOS laisse déjà cette place : remettre 24.
            .padding(.bottom, 100)
            // Toute la hauteur de l'écran, même sans cartes : sinon le fond ne couvrait
            // que le milieu et laissait deux bandes noires en haut et en bas
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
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

    // Le carnet sans aucun souvenir
    private var carnetVide: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 56))
                .foregroundStyle(.menthe.opacity(0.7))
            Text("Ton carnet est encore vide")
                .font(.title3.bold())
                .foregroundStyle(.white)
            Text("Termine une quête et garde un souvenir : il apparaîtra ici.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Les cartes et le compteur « 2 / 5 »
    private var cartes: some View {
        VStack(spacing: 24) {
            // Les cartes, qu'on fait glisser de gauche à droite
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(souvenirs) { souvenir in
                        NavigationLink {
                            CompleterSouvenirView(souvenir: souvenir)
                                .placePourTabBar()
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
    }
}

#Preview {
    @Previewable @State var onglet: Onglet = .carnet
    @Previewable @Namespace var espace

    RevoirSouvenirsView(onglet: $onglet, espaceSelection: espace)
        .modelContainer(Souvenir.apercu)
}
