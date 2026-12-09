//
//  FeuilleRecompense.swift
//  Aventure
//
//  La récompense d'un niveau, à voir en grand et à enregistrer / partager.
//
//  Les images « badgeNiveau1…10 » contiennent en bas des stats d'exemple
//  écrites dans l'image (« Camille · 13 quêtes · 36 km »). On ne montre donc
//  que le HAUT de l'image (titre du niveau + bouclier) et on écrit en dessous
//  les VRAIES stats de l'utilisateur. C'est cette carte qui est partagée.
//
//  Utilisée par NiveauSuperieurView (« Télécharger ma récompense »)
//  et ProgressionView (toucher un badge débloqué).
//

import SwiftUI

// La carte : le haut du badge + le vrai nombre de quêtes
struct CarteRecompense: View {
    let niveau: Int
    let aventures: Int
    var largeur: CGFloat = 300

    // Après le niveau 10, on garde le badge du niveau 10 (« Légende »)
    private var numeroImage: Int { min(max(niveau, 1), Aventurier.titres.count) }

    // L'image fait 1080 × 1920 ; les stats d'exemple commencent vers 1450 px.
    private let hauteurGardee: CGFloat = 1450.0 / 1080.0

    var body: some View {
        VStack(spacing: 0) {
            Image("badgeNiveau\(numeroImage)")
                .resizable()
                // Taille exacte de l'image entière (1080 × 1920)…
                .frame(width: largeur, height: largeur * 1920.0 / 1080.0)
                // …puis on ne garde que le haut : le bas (les fausses stats) est coupé
                .frame(width: largeur, height: largeur * hauteurGardee, alignment: .top)
                .clipped()
                // Fondu vers le fond, pour que la coupe ne se voie pas
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [.clear, .fondGlitch],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 60)
                }

            // Les vraies stats
            VStack(spacing: 2) {
                TitreGlitch(texte: "\(aventures)", taille: 56)
                Text(aventures > 1 ? "QUÊTES" : "QUÊTE")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.white)
            }
            .padding(.vertical, 20)
        }
        .frame(width: largeur)
        .background(Color.fondGlitch)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Badge niveau \(niveau), \(Aventurier.titre(pourNiveau: niveau)), \(aventures) quêtes")
    }
}

// La feuille : la carte en grand, un bouton pour l'enregistrer / la partager, et Fermer
struct FeuilleRecompense: View {
    let niveau: Int
    let aventures: Int

    @Environment(\.dismiss) private var fermer

    // La carte transformée en image (pour Photos, Messages…), calculée à l'ouverture
    @State private var image: Image?

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)

            CarteRecompense(niveau: niveau, aventures: aventures)

            Spacer(minLength: 0)

            if let image {
                // La feuille de partage d'iOS : « Enregistrer l'image », Messages, AirDrop…
                ShareLink(item: image,
                          preview: SharePreview("Badge \(Aventurier.titre(pourNiveau: niveau))",
                                                image: image)) {
                    Label("Enregistrer ou partager", systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .foregroundStyle(Color.fondGlitch)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.menthe, in: Capsule())
                }
            }

            Button {
                fermer()
            } label: {
                Text("Fermer")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(Capsule().stroke(.white.opacity(0.8)))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.fondGlitch.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .onAppear { image = rendreImage() }
    }

    // Dessine la carte en haute définition (× 3), comme une photo
    private func rendreImage() -> Image? {
        let rendu = ImageRenderer(content: CarteRecompense(niveau: niveau, aventures: aventures))
        rendu.scale = 3
        guard let uiImage = rendu.uiImage else { return nil }
        return Image(uiImage: uiImage)
    }
}

#Preview {
    FeuilleRecompense(niveau: 7, aventures: 13)
}
