// ⚠️ MIS DE CÔTÉ : cet écran (la carte) n'est plus utilisé dans l'app.
// Il est remplacé par RevoirSouvenirsView (les souvenirs en cartes).
// Gardé au cas où on voudrait remettre la carte plus tard.

import SwiftUI
import MapKit
import SwiftData

struct CarnetView: View {
    // La tab bar : l'onglet courant et l'identité d'animation partagée
    @Binding var onglet: Onglet
    var espaceSelection: Namespace.ID

    // Les souvenirs enregistrés avec SwiftData (se mettent à jour tout seuls)
    @Query(sort: \Souvenir.date, order: .reverse) private var souvenirs: [Souvenir]

    var body: some View {
        NavigationStack {
            Map() {
                ForEach(souvenirs) { souvenir in
                    Annotation(souvenir.titre, coordinate: souvenir.coordonnee) {
                        NavigationLink {
                            // La page du souvenir : la même que « Compléter un souvenir »,
                            // donc le texte est modifiable et enregistré tout seul
                            CompleterSouvenirView(souvenir: souvenir)
                        } label: {
                            // La photo en miniature et le nom sur la carte (comme l'app Photos)
                            VStack(spacing: 4) {
                                souvenir.image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(.white, lineWidth: 3))
                                    .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                                Text(souvenir.titre)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(.carteGlitch, in: Capsule())
                            }
                        }
                    }
                    // Cache le petit nom par défaut (remplacé par le nôtre)
                    .annotationTitles(.hidden)
                }
            }
            // Carte sobre : couleurs atténuées, sans les lieux d'Apple
            .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
            // Barre posée sur cette page seulement : dans le NavigationStack,
            // donc absente des écrans poussés par-dessus.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                TabBarView(ongletChoisi: $onglet, espaceSelection: espaceSelection)
            }
        }
        // Carte et page du souvenir en sombre, comme le reste de l'app
        .environment(\.colorScheme, .dark)
    }
}

#Preview {
    @Previewable @State var onglet: Onglet = .carnet
    @Previewable @Namespace var espace

    CarnetView(onglet: $onglet, espaceSelection: espace)
        .modelContainer(Souvenir.apercu)
}
