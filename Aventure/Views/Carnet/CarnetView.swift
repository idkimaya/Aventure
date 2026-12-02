import SwiftUI
import MapKit

struct CarnetView: View {
    var body: some View {
        NavigationStack {
            Map {
                ForEach(exemplesSouvenirs) { souvenir in
                    Annotation(souvenir.titre, coordinate: souvenir.coordonnee) {
                        NavigationLink {
                            // La page qui s'ouvre
                            ScrollView {
                                VStack(alignment: .leading, spacing: 12) {
                                    Image(souvenir.photo)
                                        .resizable()
                                        .scaledToFit()
                                    Text(souvenir.ville)
                                    Text(souvenir.description)
                                }
                                .padding()
                            }
                            .navigationTitle(souvenir.titre)
                        } label: {
                            // L'icône sur la carte
                            Image(systemName: souvenir.icone)
                                .padding(10)
                                .background(.white, in: Circle())
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    CarnetView()
}
