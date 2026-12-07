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
            // Étiquette du type : « spatiale » en vert, « cognitive » en bleu
            Text(quete.type.rawValue)
                .font(.caption.monospaced())
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(quete.type == .spatiale ? Color("menthe") : Color.indigo.opacity(0.4),
                            in: Capsule())
                .foregroundStyle(quete.type == .spatiale ? Color("fondGlitch") : .white)

            Image(systemName: quete.icone)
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
            } else {
                Text("\(quete.duree) min · \(quete.disponibles) dispo")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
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
