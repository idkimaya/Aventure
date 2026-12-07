//
//  BandesGlitch.swift
//  Aventure
//
//  Quelques fines bandes de couleur en fond, comme un écran qui « bugge ».
//  Purement décoratif : on ne peut pas les toucher et VoiceOver les ignore.
//

import SwiftUI

struct BandesGlitch: View {
    // Chaque bande : y = hauteur (0 = haut de l'écran, 1 = bas),
    // x = où elle commence, largeur = sa longueur (en part de la largeur de l'écran)
    let bandes: [(y: Double, x: Double, largeur: Double, couleur: Color)] = [
        // Les deux bandes du haut restent au-dessus du titre et du bouton fermer
        (y: 0.018, x: 0.60, largeur: 0.35, couleur: .menthe),
        (y: 0.03, x: 0.70, largeur: 0.18, couleur: .bug),
        (y: 0.14, x: 0.00, largeur: 0.25, couleur: .bug),
        (y: 0.88, x: 0.05, largeur: 0.35, couleur: .menthe),
        (y: 0.895, x: 0.15, largeur: 0.15, couleur: .bug),
        (y: 0.93, x: 0.65, largeur: 0.35, couleur: .menthe),
    ]

    var body: some View {
        Canvas { context, taille in
            for bande in bandes {
                let rectangle = CGRect(x: bande.x * taille.width,
                                       y: bande.y * taille.height,
                                       width: bande.largeur * taille.width,
                                       height: 3)
                context.fill(Path(rectangle), with: .color(bande.couleur.opacity(0.4)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    BandesGlitch()
        .background(.fondGlitch)
}
