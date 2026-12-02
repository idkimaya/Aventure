import SwiftUI
import MapKit

struct CarnetView: View {
    var body: some View {
        NavigationStack {
            Map() {
                ForEach(exemplesSouvenirs) { souvenir in
                    Annotation(souvenir.titre, coordinate: souvenir.coordonnee) {
                        NavigationLink {
                            // La page qui s'ouvre
                            ScrollView {
                                VStack(alignment: .leading, spacing: 12) {
                                    Image(souvenir.photo)
                                        .resizable()
                                        .scaledToFit()
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    Text(souvenir.titre)
                                        .font(.largeTitle.bold())
                                        .foregroundStyle(.white)
                                    Text("\(souvenir.ville) · \(souvenir.date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "fr_FR"))))")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.menthe)
                                    Text(souvenir.description)
                                        .foregroundStyle(.white)
                                }
                                .padding()
                            }
                            .background(.fondGlitch)
                        } label: {
                            // La photo en miniature et le nom sur la carte (comme l'app Photos)
                            VStack(spacing: 4) {
                                Image(souvenir.photo)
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
        }
        // Carte et page du souvenir en sombre, comme le reste de l'app
        .environment(\.colorScheme, .dark)
    }
}

#Preview {
    CarnetView()
}
