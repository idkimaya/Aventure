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

    // Les écrans ouverts (vient de QueteDuJourView)
    @Binding var chemin: [EtapeQuete]

    // La durée choisie (on la change en touchant la pastille du temps)
    @State private var dureeChoisie: Int

    // Pour revenir en arrière avec « Pas maintenant »
    @Environment(\.dismiss) private var retour

    init(quete: Quete, chemin: Binding<[EtapeQuete]>) {
        self.quete = quete
        self._chemin = chemin
        self._dureeChoisie = State(initialValue: quete.duree)
    }

    // Les durées proposées : 5, 10, 15 min (+ la durée prévue si elle est différente)
    private var dureesPossibles: [Int] {
        Array(Set([5, 10, 15, quete.duree])).sorted()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                TitreGlitch(texte: quete.titre, surUneLigne: false)

                infos
                consigne
                sectionsRepliables
                conseilSecurite
            }
            .padding(20)
        }
        .fondAvecGlitch()
        // Les boutons restent collés en bas de l'écran
        .safeAreaInset(edge: .bottom) { boutons }
    }

    // MARK: - Les morceaux de l'écran

    // La pastille de durée : on la touche pour choisir 5, 10 ou 15 min
    private var infos: some View {
        Menu {
            Picker("Durée", selection: $dureeChoisie) {
                ForEach(dureesPossibles, id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            }
        } label: {
            PastilleQuete {
                HStack(spacing: 6) {
                    Label("environ \(dureeChoisie) minutes", systemImage: "timer")
                    // La petite flèche montre qu'on peut toucher pour changer
                    Image(systemName: "chevron.down")
                        .font(.caption2.bold())
                }
            }
        }
        .accessibilityLabel("Durée : environ \(dureeChoisie) minutes")
        .accessibilityHint("Touche pour choisir une autre durée")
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
            SectionRepliableQuete(titre: "Pourquoi c'est bien", icone: "sparkles") {
                Text(quete.bienfaits)
            }

            Divider().overlay(.white.opacity(0.1))

            SectionRepliableQuete(titre: "Ce qu'il te faut", icone: "backpack") {
                VStack(alignment: .leading, spacing: 6) {
                    if quete.materiel.isEmpty {
                        Text("Rien, juste toi.")
                    } else {
                        ForEach(quete.materiel, id: \.self) { objet in
                            Text("• \(objet)")
                        }
                    }
                }
            }
        }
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
        // Fond plein : les bandes glitch du fond ne passent pas à travers le texte
        .background(Color("fondGlitch"), in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15))
        }
    }

    private var boutons: some View {
        VStack(spacing: 12) {
            Button {
                chemin.append(.exploration(quete, duree: dureeChoisie))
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

// Une section qui s'ouvre et se ferme quand on touche son titre
private struct SectionRepliableQuete<Contenu: View>: View {
    let titre: String
    let icone: String
    @ViewBuilder let contenu: Contenu

    @State private var estOuverte = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { estOuverte.toggle() }
            } label: {
                HStack {
                    Label(titre, systemImage: icone)
                        .foregroundStyle(.white)
                    Spacer()
                    // La flèche tourne vers le bas quand c'est ouvert
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color("menthe"))
                        .rotationEffect(.degrees(estOuverte ? 90 : 0))
                }
                .contentShape(Rectangle())  // toute la ligne est cliquable
            }
            .buttonStyle(.plain)

            if estOuverte {
                contenu
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
            }
        }
        .padding(14)
    }
}

// Une petite pastille arrondie (durée, déplacement, énergie)
private struct PastilleQuete<Contenu: View>: View {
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
        QueteDetailView(quete: Quete.exemples()[4], chemin: .constant([]))  // « Pile ou face » : avec du matériel
    }
    .modelContainer(for: [Quete.self, Aventurier.self], inMemory: true)
}
