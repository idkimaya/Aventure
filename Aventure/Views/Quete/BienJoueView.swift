//
//  BienJoueView.swift
//  Aventure
//
//  Écran « Bien joué ! » : la quête est finie, on garde un souvenir.
//  C'est « Enregistrer le souvenir » qui valide la quête (+50 points)
//  et ajoute le souvenir au Carnet. « Passer » revient sans rien valider.
//

import SwiftUI
import SwiftData

struct BienJoueView: View {
    let quete: Quete

    // Les écrans ouverts (vient de QueteDuJourView)
    @Binding var chemin: [EtapeQuete]

    @Environment(\.modelContext) private var contexte
    @Query private var quetes: [Quete]
    @Query private var aventuriers: [Aventurier]

    // Le texte tapé dans « Note pour ton carnet »
    @State private var note = ""

    // Nombre de quêtes de la semaine en comptant celle-ci (ex : 1 / 2)
    private var numeroDeLaSemaine: Int {
        min(quetes.filter(\.faiteCetteSemaine).count + 1, 2)
    }

    // On ne peut enregistrer qu'un souvenir avec du texte
    private var noteVide: Bool {
        note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var dateDuJour: String {
        Date.now.formatted(.dateTime.day().month(.abbreviated)
            .locale(Locale(identifier: "fr_FR")))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                enTete
                Text("[ garde le souvenir ]")
                    .font(.footnote.monospaced())
                    .foregroundStyle(Color("menthe"))
                zonePhoto
                zoneNote
                placerSurLaCarte
            }
            .padding(20)
        }
        .background(Color("fondGlitch"))
        .safeAreaInset(edge: .bottom) { basDePage }
        // Pas de bouton retour : on sort avec « Passer » ou « Enregistrer »
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Les morceaux de l'écran

    private var enTete: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("[ quête terminée · \(dateDuJour) ]")
                    .font(.footnote.monospaced())
                    .foregroundStyle(Color("menthe"))
                Spacer()
                Button("Passer") {
                    chemin.removeAll()   // retour à Quête du jour, rien n'est validé
                }
                .foregroundStyle(.white.opacity(0.6))
            }

            Text("Bien joué !")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Tu as changé de perspective.")
                .foregroundStyle(.white.opacity(0.7))

            // « 1 / 2 cette semaine » avec 2 petites barres
            HStack(spacing: 8) {
                Text("\(numeroDeLaSemaine) / 2 cette semaine")
                HStack(spacing: 2) {
                    ForEach(1...2, id: \.self) { numero in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(numero <= numeroDeLaSemaine ? Color("menthe") : .white.opacity(0.2))
                            .frame(width: 5, height: 12)
                    }
                }
            }
            .font(.caption.monospaced())
            .foregroundStyle(Color("menthe"))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay { Capsule().stroke(Color("menthe").opacity(0.6)) }
        }
    }

    // La photo n'est pas encore possible (à voir avec Litan) : zone affichée, désactivée
    private var zonePhoto: some View {
        VStack(spacing: 12) {
            Image(systemName: "camera")
                .font(.title2)
            Text("Ajoute une photo ou une vidéo")
                .font(.headline)
            Text("Bientôt disponible")
                .font(.caption.monospaced())
        }
        .foregroundStyle(.white.opacity(0.4))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(.white.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [5]))
        }
    }

    private var zoneNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Note pour ton carnet")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))

            ZStack(alignment: .topLeading) {
                // Texte gris affiché tant que rien n'est écrit
                if note.isEmpty {
                    Text("Ce que j'ai remarqué, ce que j'ai ressenti…")
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.top, 8)
                        .padding(.leading, 5)
                }
                TextEditor(text: $note)
                    .foregroundStyle(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 100)
            }
        }
        .padding(14)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 16))
    }

    // Le GPS n'est pas encore branché (à voir avec le groupe) : interrupteur désactivé
    private var placerSurLaCarte: some View {
        HStack(spacing: 14) {
            Image(systemName: "mappin")
                .foregroundStyle(Color("menthe"))
                .frame(width: 36, height: 36)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text("Placer sur la carte")
                    .foregroundStyle(.white)
                Text("Bientôt disponible")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Toggle("", isOn: .constant(false))
                .labelsHidden()
                .disabled(true)
        }
        .padding(14)
        .overlay { RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15)) }
    }

    private var basDePage: some View {
        VStack(spacing: 12) {
            Text("Tes souvenirs restent privés.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.5))

            Button {
                enregistrerLeSouvenir()
            } label: {
                Text("Enregistrer le souvenir")
                    .font(.headline)
                    .foregroundStyle(Color("fondGlitch"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("menthe"), in: Capsule())
            }
            // Grisé tant que la note est vide
            .disabled(noteVide)
            .opacity(noteVide ? 0.4 : 1)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .background(Color("fondGlitch"))
    }

    // MARK: - Enregistrer

    private func enregistrerLeSouvenir() {
        // 1. La quête est validée aujourd'hui
        quete.dateFaite = .now

        // 2. +50 points pour l'aventurier : 100 points = 1 niveau
        if let aventurier = aventuriers.first {
            aventurier.aventures += 1
            aventurier.progression += 0.5
            if aventurier.progression >= 1 {
                aventurier.niveau += 1
                aventurier.progression -= 1   // on garde les points en trop
            }
        }

        // 3. Le souvenir est ajouté au Carnet (modèle Souvenir de Litan, pas modifié)
        let souvenir = Souvenir(
            titre: quete.titre,
            ville: "Lieu à préciser",   // pas encore de GPS
            date: .now,
            latitude: 46.6,             // position provisoire (centre de la France)
            longitude: 1.9,             // en attendant le GPS
            icone: quete.icone,
            photo: "",                  // pas encore de photo
            texte: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        contexte.insert(souvenir)

        // 4. Retour à Quête du jour
        chemin.removeAll()
    }
}

#Preview {
    NavigationStack {
        BienJoueView(quete: Quete.exemples()[0], chemin: .constant([]))
    }
    .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self], inMemory: true)
}
