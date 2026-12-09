//
//  ExplorationView.swift
//  Aventure
//
//  Écran « En exploration » : la quête est lancée. On affiche la consigne,
//  un compte à rebours, et on invite à ranger son téléphone.
//

import SwiftUI
import SwiftData

struct ExplorationView: View {
    let quete: Quete

    // Les écrans ouverts (vient de QueteDuJourView)
    @Binding var chemin: [EtapeQuete]

    // L'heure de début et de fin de la quête (début + la durée)
    @State private var heureDeDebut: Date
    @State private var heureDeFin: Date

    // true = l'alerte « Abandonner la quête ? » est affichée
    @State private var confirmerAbandon = false

    // La musique de la quête (dossier « Sons »). Elle continue quand on range
    // le téléphone (écran verrouillé), puisque l'écran dit « Range ton téléphone ».
    @State private var musique = LecteurMusique(fichier: "MusiqueAventure", extensionFichier: "mp3",
                                                enArrierePlan: true)

    // Musique en pause ou non : le choix est gardé pour les prochaines quêtes
    @AppStorage("musiqueQueteActive") private var musiqueActive = true

    init(quete: Quete, chemin: Binding<[EtapeQuete]>) {
        self.quete = quete
        self._chemin = chemin
        let maintenant = Date.now
        self._heureDeDebut = State(initialValue: maintenant)
        self._heureDeFin = State(initialValue: maintenant.addingTimeInterval(Double(quete.duree) * 60))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            barreDuHaut
            Spacer()
            consigne
            rappel
            Spacer()
            boutonTrouve
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color("fondGlitch"))
        // Pas de bouton retour : on sort avec « Abandonner » ou « J'ai trouvé ! »
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        // La musique joue pendant la quête, et s'arrête quand on quitte l'écran
        // (« J'ai trouvé ! » ou « Abandonner »)
        .onAppear {
            if musiqueActive { musique.jouer() }
        }
        .onDisappear { musique.arreter() }
        .onChange(of: musiqueActive) { _, active in
            if active { musique.jouer() } else { musique.arreter() }
        }
        .alert("Abandonner la quête ?", isPresented: $confirmerAbandon) {
            Button("Abandonner", role: .destructive) {
                chemin.removeAll()   // retour direct à Quête du jour
            }
            Button("Continuer", role: .cancel) {}
        } message: {
            Text("Tu pourras la reprendre plus tard, elle reste disponible.")
        }
    }

    // MARK: - Les morceaux de l'écran

    // « ● en exploration · 14:32 » à gauche, puis le bouton musique et « Abandonner » à droite
    private var barreDuHaut: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color("menthe"))
                    .frame(width: 6, height: 6)
                Text("en exploration ·")
                // Compte à rebours qui descend tout seul jusqu'à 0:00
                Text(timerInterval: heureDeDebut...heureDeFin, countsDown: true)
                    .monospacedDigit()
            }
            .font(.footnote.monospaced())
            .foregroundStyle(Color("menthe"))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay { Capsule().stroke(Color("menthe")) }

            Spacer()

            // Met la musique en pause / la relance (elle reprend là où elle s'était arrêtée)
            Button {
                musiqueActive.toggle()
            } label: {
                Image(systemName: musiqueActive ? "pause.fill" : "play.fill")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.8))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.1), in: Circle())
            }
            .accessibilityLabel(musiqueActive ? "Mettre la musique en pause" : "Relancer la musique")

            Button("Abandonner") { confirmerAbandon = true }
                .foregroundStyle(.white.opacity(0.6))
        }
    }

    private var consigne: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("[ \(quete.titre.lowercased()) · \(quete.duree) min ]")
                .font(.footnote.monospaced())
                .foregroundStyle(Color("menthe"))
            Text(quete.consigne)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // Le petit trait vert, puis « Range ton téléphone. »
    private var rappel: some View {
        VStack(alignment: .leading, spacing: 20) {
            Capsule()
                .fill(Color("menthe"))
                .frame(width: 40, height: 3)

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "eye")
                    .font(.title3)
                    .foregroundStyle(Color("menthe"))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Range ton téléphone.")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Reviens ici quand tu as terminé ta quête.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
        }
    }

    private var boutonTrouve: some View {
        Button {
            chemin.append(.bienJoue(quete))
        } label: {
            Text("J'ai trouvé !")
                .font(.headline)
                .foregroundStyle(Color("fondGlitch"))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color("menthe"), in: Capsule())
        }
    }
}

#Preview {
    NavigationStack {
        ExplorationView(quete: Quete.exemples()[3], chemin: .constant([]))  // « Prends la 3e rue à gauche »
    }
    .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self], inMemory: true)
}
