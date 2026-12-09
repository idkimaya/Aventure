//
//  ExplicationTypeQueteView.swift
//  Aventure
//
//  Page qui explique ce qu'est une quête spatiale ou cognitive.
//  Elle s'ouvre seulement la 1re fois qu'on touche une quête de ce type
//  (voir QueteDuJourView) : ceux qui connaissent déjà ne la revoient pas.
//

import SwiftUI

// Identifiable : pour ouvrir la page avec .sheet(item:)
extension TypeQuete: Identifiable {
    var id: String { rawValue }
}

// Les textes de la page, selon le type de quête
extension TypeQuete {
    var titreExplication: String {
        switch self {
        case .spatiale:  return "C'est quoi, une quête spatiale ?"
        case .cognitive: return "C'est quoi, une quête cognitive ?"
        }
    }

    var iconeExplication: String {
        switch self {
        case .spatiale:  return "map"
        case .cognitive: return "brain.head.profile"
        }
    }

    // Les 3 points clés : (icône, texte)
    var pointsExplication: [(icone: String, texte: String)] {
        switch self {
        case .spatiale:
            return [
                ("figure.walk", "Tu sors de chez toi et tu explores un endroit où tu ne vas jamais, juste à côté."),
                ("eye", "Tu regardes autrement un trajet que tu fais tous les jours."),
                ("sparkles", "Ton cerveau enregistre de nouveaux repères : c'est bon pour la mémoire et la curiosité.")
            ]
        case .cognitive:
            return [
                ("hand.raised", "Tu changes une petite habitude : la main que tu utilises, ta façon de dire bonjour…"),
                ("house", "Pas besoin de sortir : ça se fait souvent sur place, en quelques minutes."),
                ("sparkles", "Briser un automatisme oblige ton cerveau à rester attentif et à créer de nouveaux chemins.")
            ]
        }
    }
}

struct ExplicationTypeQueteView: View {
    let type: TypeQuete

    @Environment(\.dismiss) private var fermer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Étiquette du type, comme sur la carte
                Text(type.rawValue)
                    .font(.caption.monospaced())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(type == .spatiale ? Color("menthe") : Color.indigo.opacity(0.4),
                                in: Capsule())
                    .foregroundStyle(type == .spatiale ? Color("fondGlitch") : .white)

                Image(systemName: type.iconeExplication)
                    .font(.system(size: 44))
                    .foregroundStyle(Color("menthe"))

                Text(type.titreExplication)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Text(type.description)
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.7))

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(type.pointsExplication, id: \.texte) { point in
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: point.icone)
                                .font(.title3)
                                .foregroundStyle(Color("menthe"))
                                .frame(width: 40, height: 40)
                                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                            Text(point.texte)
                                .foregroundStyle(.white.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 18))
            }
            .padding(24)
        }
        .background(Color("fondGlitch"))
        // Le bouton reste collé en bas
        .safeAreaInset(edge: .bottom) {
            Button {
                fermer()
            } label: {
                Text("J'ai compris")
                    .font(.headline)
                    .foregroundStyle(Color("fondGlitch"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("menthe"), in: Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .background(Color("fondGlitch"))
        }
    }
}

#Preview("Spatiale") {
    ExplicationTypeQueteView(type: .spatiale)
}

#Preview("Cognitive") {
    ExplicationTypeQueteView(type: .cognitive)
}
