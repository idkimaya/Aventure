//
//  BienJoueView.swift
//  Aventure
//
//  Écran « Bien joué ! » : la quête est finie, on garde un souvenir.
//  « Enregistrer le souvenir » valide la quête (+50 points) et ajoute
//  le souvenir au Carnet. « Passer » valide aussi la quête, mais sans souvenir.
//

import SwiftUI
import SwiftData
import PhotosUI

struct BienJoueView: View {
    let quete: Quete

    // Les écrans ouverts (vient de QueteDuJourView)
    @Binding var chemin: [EtapeQuete]

    @Environment(\.modelContext) private var contexte
    @Query private var quetes: [Quete]
    @Query private var aventuriers: [Aventurier]

    // Le texte tapé dans « Note pour ton carnet »
    @State private var note = ""

    // La photo choisie dans la galerie, puis la photo elle-même (nil = pas de photo)
    @State private var selectionGalerie: PhotosPickerItem?
    @State private var photo: Data?

    // Le niveau qu'on vient d'atteindre (nil = pas de nouveau niveau).
    // Dès qu'il a une valeur, l'écran NiveauSuperieurView s'ouvre :
    // ça arrive à la 2e quête validée (2 quêtes = 1 niveau).
    @State private var niveauAtteint: BadgeAffiche?

    // true dès que la quête est validée : un 2e toucher (double-tap sur « Passer »
    // ou « Enregistrer » pendant l'animation de retour) ne redonne pas +50 points
    @State private var dejaValidee = false

    // true = la quête a été validée avec un souvenir (« Enregistrer »), false = « Passer ».
    // Sert au message de l'écran « Niveau atteint ! ».
    @State private var souvenirEnregistre = false

    // Nombre de quêtes de la semaine en comptant celle-ci (ex : 1 / 2)
    private var numeroDeLaSemaine: Int {
        min(quetes.filter(\.faiteCetteSemaine).count + 1, 2)
    }

    // On ne peut enregistrer qu'un souvenir avec du texte ou une photo
    private var noteVide: Bool {
        note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    private var souvenirVide: Bool {
        noteVide && photo == nil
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
            }
            .padding(20)
        }
        .fondAvecGlitch()
        .safeAreaInset(edge: .bottom) { basDePage }
        // Pas de bouton retour : on sort avec « Passer » ou « Enregistrer »
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        // L'écran « Niveau atteint ! » (plein écran). En le fermant
        // (« Retour aux quêtes »), on revient à la page Quête du jour.
        .fullScreenCover(item: $niveauAtteint, onDismiss: { chemin.removeAll() }) { atteint in
            NiveauSuperieurView(niveau: atteint.id,
                                aventures: aventuriers.first?.aventures ?? 0,
                                avecSouvenir: souvenirEnregistre)
        }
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
                    validerLaQuete()   // la quête compte, mais pas de souvenir au Carnet
                }
                .foregroundStyle(.white.opacity(0.6))
                .disabled(dejaValidee)
            }

            TitreGlitch(texte: "Bien joué !")
            Text("Tu as changé de perspective.")
                .foregroundStyle(.white.opacity(0.7))

            // « 1 / 2 cette semaine »
            Text("\(numeroDeLaSemaine) / 2 cette semaine")
                .font(.caption.monospaced())
                .foregroundStyle(Color("menthe"))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .overlay { Capsule().stroke(Color("menthe").opacity(0.6)) }
        }
    }

    // Toucher la zone ouvre la galerie ; la photo choisie s'affiche dedans
    private var zonePhoto: some View {
        PhotosPicker(selection: $selectionGalerie, matching: .images) {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(alignment: .bottomTrailing) {
                        Label("Changer", systemImage: "photo")
                            .font(.caption.bold())
                            .foregroundStyle(Color("fondGlitch"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color("menthe"), in: Capsule())
                            .padding(10)
                    }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "camera")
                        .font(.title2)
                    Text("Ajoute une photo")
                        .font(.headline)
                    Text("Depuis ta galerie")
                        .font(.caption.monospaced())
                }
                .foregroundStyle(.white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color("menthe").opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [5]))
                }
            }
        }
        .buttonStyle(.plain)
        // Quand on choisit une photo, on la charge
        .onChange(of: selectionGalerie) { _, choix in
            Task {
                photo = try? await choix?.loadTransferable(type: Data.self)
            }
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
            // Grisé tant qu'il n'y a ni texte ni photo (et une fois la quête validée)
            .disabled(souvenirVide || dejaValidee)
            .opacity(souvenirVide ? 0.4 : 1)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .background(Color("fondGlitch"))
    }

    // MARK: - Enregistrer

    private func enregistrerLeSouvenir() {
        // Déjà validée : on n'ajoute pas un 2e souvenir identique au Carnet
        guard !dejaValidee else { return }

        // Le souvenir est ajouté au Carnet (modèle Souvenir de Litan, pas modifié)
        let souvenir = Souvenir(
            titre: quete.titre,
            ville: "Lieu à préciser",   // pas encore de GPS
            date: .now,
            latitude: 46.6,             // position provisoire (centre de la France)
            longitude: 1.9,             // en attendant le GPS
            icone: quete.icone,
            photo: "",                  // pas d'image des Assets…
            texte: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        souvenir.photoChoisie = photo   // …mais la photo de la galerie, si elle existe
        contexte.insert(souvenir)
        souvenirEnregistre = true

        // Puis la quête est validée (comme avec « Passer »)
        validerLaQuete()
    }

    // Valide la quête, avec ou sans souvenir (« Enregistrer » ou « Passer »)
    private func validerLaQuete() {
        // Une seule validation par passage sur cet écran
        guard !dejaValidee else { return }
        dejaValidee = true

        // 1. La quête est validée aujourd'hui
        quete.dateFaite = .now

        // 2. +50 points pour l'aventurier : 100 points = 1 niveau
        //    (le calcul est dans TitresAventurier.swift : validerUneQuete)
        let niveauAvant = aventuriers.first?.niveau ?? 1
        aventuriers.first?.validerUneQuete()
        let niveauApres = aventuriers.first?.niveau ?? 1

        // 3. On enregistre tout de suite (comme dans CompleterSouvenirView)
        try? contexte.save()

        // 4. Nouveau niveau (2e quête) : on montre l'écran « Niveau atteint ! »,
        //    le retour à Quête du jour se fera quand on le fermera.
        //    Sinon (1re quête) : retour direct à Quête du jour.
        if niveauApres > niveauAvant {
            niveauAtteint = BadgeAffiche(id: niveauApres)
        } else {
            chemin.removeAll()
        }
    }
}

#Preview {
    NavigationStack {
        BienJoueView(quete: Quete.exemples()[0], chemin: .constant([]))
    }
    .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self], inMemory: true)
}
