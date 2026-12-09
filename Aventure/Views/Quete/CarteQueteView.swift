//
//  CarteQueteView.swift
//  Aventure
//
//  Une carte de quête (spatiale ou cognitive) sur la page Quête du jour.
//

import SwiftUI
import SwiftData

struct CarteQueteView: View {
    let quete: Quete
    let estSelectionnee: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Étiquette du type : « Spatiale » en vert, « Cognitive » en violet
            EtiquetteTypeQuete(type: quete.type)

            // L'icône du type : une carte (spatiale) ou un cerveau (cognitive)
            Image(systemName: quete.type.iconeExplication)
                .font(.title3)
                .foregroundStyle(Color("menthe"))

            Text(quete.titre)
                .font(.headline)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            if quete.faiteCetteSemaine {
                // Quête validée cette semaine
                Label("Faite", systemImage: "checkmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundStyle(Color("menthe"))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            // Contour vert quand la carte est choisie
            RoundedRectangle(cornerRadius: 16)
                .stroke(estSelectionnee ? Color("menthe") : .white.opacity(0.1),
                        lineWidth: estSelectionnee ? 2 : 1)
        }
        // Une quête faite est grisée
        .opacity(quete.faiteCetteSemaine ? 0.5 : 1)
    }
}

// L'étiquette « Spatiale » / « Cognitive » (cartes et page d'explication)
struct EtiquetteTypeQuete: View {
    let type: TypeQuete

    var body: some View {
        Text(type.rawValue.capitalized)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(type == .spatiale ? Color("menthe") : Color.indigo, in: Capsule())
            .foregroundStyle(type == .spatiale ? Color("fondGlitch") : .white)
    }
}

#Preview {
    HStack {
        CarteQueteView(quete: Quete.exemples()[3], estSelectionnee: true)
        CarteQueteView(quete: Quete.exemples()[5], estSelectionnee: false)
    }
    .fixedSize(horizontal: false, vertical: true)  // les cartes gardent leur taille normale
    .padding()
    .background(Color("fondGlitch"))
    .modelContainer(for: [Quete.self, Aventurier.self], inMemory: true)
}
