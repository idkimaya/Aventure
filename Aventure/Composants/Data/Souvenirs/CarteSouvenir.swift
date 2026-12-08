//
//  CarteSouvenir.swift
//  Aventure
//
//  Une carte de l'écran « Carnet de souvenirs » : la photo en grand,
//  avec juste le titre et « ville · date » en bas. Rien de plus.
//

import SwiftUI
import SwiftData

struct CarteSouvenir: View {
    let souvenir: Souvenir

    var body: some View {
        // La carte prend toute la place qu'on lui donne ; la photo la remplit
        // (un peu rognée sur les côtés si la carte est plus haute que la photo)
        Color.carteGlitch
            .overlay {
                if !souvenir.aUnePhoto {
                    // Souvenir sans photo : la même icône pour tous
                    Image(systemName: Souvenir.iconeSansPhoto)
                        .font(.system(size: 64))
                        .foregroundStyle(.menthe.opacity(0.6))
                } else {
                    souvenir.image
                        .resizable()
                        .scaledToFill()
                }
            }
            // Dégradé sombre en bas, pour que le texte reste lisible sur la photo
            .overlay {
                LinearGradient(colors: [.clear, .fondGlitch.opacity(0.9)],
                               startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    TitreGlitch(texte: souvenir.titre, taille: 28)
                    Text("\(souvenir.ville) · \(souvenir.dateTexte)")
                        .font(.subheadline.bold())
                        .foregroundStyle(.menthe)
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.1)))
    }
}

#Preview {
    CarteSouvenir(souvenir: Souvenir.exemples()[0])
        .padding(32)
        .background(.fondGlitch)
        .modelContainer(Souvenir.apercu)
}
