//
//  CompleterSouvenirView.swift
//  Aventure
//
//  L'écran pour compléter le texte d'un souvenir.
//  Pas de bouton « Enregistrer » : grâce à @Bindable, chaque lettre tapée
//  modifie directement le souvenir, et SwiftData l'enregistre tout seul.
//

import SwiftUI
import SwiftData

struct CompleterSouvenirView: View {
    // Lien direct avec le souvenir enregistré dans SwiftData
    @Bindable var souvenir: Souvenir

    // Pour revenir à la liste
    @Environment(\.dismiss) private var fermer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Photo entière (scaledToFit = rien n'est coupé), limitée en hauteur
                // pour que la zone de texte reste visible sous la photo
                Image(souvenir.photo)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .frame(maxHeight: 300)
                    .frame(maxWidth: .infinity)

                Text(souvenir.titre)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("\(souvenir.ville) · \(souvenir.dateTexte)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.menthe)

                // Le texte du souvenir, modifiable
                TextEditor(text: $souvenir.texte)
                    .foregroundStyle(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 220)
                    .padding(12)
                    .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .background(.fondGlitch)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Terminé") { fermer() }
            }
        }
    }
}

#Preview {
    NavigationStack {
        CompleterSouvenirView(souvenir: Souvenir.exemples()[0])
    }
    .modelContainer(Souvenir.apercu)
    .environment(\.colorScheme, .dark)
}
