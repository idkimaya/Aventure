//
//  QueteDetailView.swift
//  Aventure
//
//  Écran Détail : tout ce qu'il faut savoir sur la quête avant de la lancer
//  (consigne, bienfaits, matériel, conseil de sécurité).
//

import SwiftUI
import SwiftData

struct QueteDetailView: View {
    let quete: Quete

    // Pour revenir en arrière avec « Pas maintenant »
    @Environment(\.dismiss) private var retour

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(quete.titre)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                infos
                consigne
                sectionsRepliables
                conseilSecurite
            }
            .padding(20)
        }
        .background(Color("fondGlitch"))
        // Les boutons restent collés en bas de l'écran
        .safeAreaInset(edge: .bottom) { boutons }
    }

    // MARK: - Les morceaux de l'écran

    // Les 3 petites pastilles : durée, déplacement, énergie
    private var infos: some View {
        HStack(spacing: 8) {
            Pastille {
                Label("\(quete.duree) min", systemImage: "timer")
            }
            Pastille {
                Label(quete.deplacement,
                      systemImage: quete.deplacement == "À pied" ? "figure.walk" : "house")
            }
            Pastille {
                HStack(spacing: 6) {
                    Text("Énergie")
                    // 4 petites barres : celles de l'énergie sont remplies
                    HStack(spacing: 2) {
                        ForEach(1...4, id: \.self) { numero in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(numero <= quete.energie ? Color("menthe") : .white.opacity(0.2))
                                .frame(width: 5, height: 12)
                        }
                    }
                }
            }
        }
    }

    private var consigne: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("[ ta consigne ]")
                .font(.footnote.monospaced())
                .foregroundStyle(Color("menthe"))
            Text(quete.consigne)
                .font(.title2.bold())
                .foregroundStyle(.white)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.1))
        }
    }

    // « Pourquoi c'est bien » et « Ce qu'il te faut » s'ouvrent au toucher
    private var sectionsRepliables: some View {
        VStack(spacing: 0) {
            DisclosureGroup {
                Text(quete.bienfaits)
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
            } label: {
                Label("Pourquoi c'est bien", systemImage: "sparkles")
                    .foregroundStyle(.white)
            }
            .padding(14)

            Divider().overlay(.white.opacity(0.1))

            DisclosureGroup {
                VStack(alignment: .leading, spacing: 6) {
                    if quete.materiel.isEmpty {
                        Text("Rien, juste toi.")
                    } else {
                        ForEach(quete.materiel, id: \.self) { objet in
                            Text("• \(objet)")
                        }
                    }
                }
                .foregroundStyle(.white.opacity(0.8))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
            } label: {
                Label("Ce qu'il te faut", systemImage: "backpack")
                    .foregroundStyle(.white)
            }
            .padding(14)
        }
        .tint(Color("menthe"))
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 16))
    }

    private var conseilSecurite: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.shield")
                .font(.title3)
                .foregroundStyle(Color("menthe"))
                .frame(width: 40, height: 40)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            Text(quete.conseil)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15))
        }
    }

    private var boutons: some View {
        VStack(spacing: 12) {
            NavigationLink {
                // L'écran « En exploration » arrive à l'étape suivante
                Text("En exploration (bientôt)")
            } label: {
                Text("Je relève le défi")
                    .font(.headline)
                    .foregroundStyle(Color("fondGlitch"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("menthe"), in: Capsule())
            }

            Button {
                retour()
            } label: {
                Text("Pas maintenant")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay { Capsule().stroke(.white.opacity(0.8)) }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .background(Color("fondGlitch"))
    }
}

// Une petite pastille arrondie (durée, déplacement, énergie)
private struct Pastille<Contenu: View>: View {
    @ViewBuilder let contenu: Contenu

    var body: some View {
        contenu
            .font(.caption.monospaced())
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.08), in: Capsule())
    }
}

#Preview {
    NavigationStack {
        QueteDetailView(quete: Quete.exemples()[4])  // « Pile ou face » : avec du matériel
    }
    .modelContainer(for: [Quete.self, Aventurier.self], inMemory: true)
}
