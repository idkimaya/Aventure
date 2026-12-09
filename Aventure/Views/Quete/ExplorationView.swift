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
    let duree: Int   // en minutes, choisie sur l'écran Détail

    // Les écrans ouverts (vient de QueteDuJourView)
    @Binding var chemin: [EtapeQuete]

    // L'heure de début et de fin de la quête (début + la durée)
    @State private var heureDeDebut: Date
    @State private var heureDeFin: Date

    // true = l'alerte « Abandonner la quête ? » est affichée
    @State private var confirmerAbandon = false

    init(quete: Quete, duree: Int, chemin: Binding<[EtapeQuete]>) {
        self.quete = quete
        self.duree = duree
        self._chemin = chemin
        let maintenant = Date.now
        self._heureDeDebut = State(initialValue: maintenant)
        self._heureDeFin = State(initialValue: maintenant.addingTimeInterval(Double(duree) * 60))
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
        .fondAvecGlitch()
        // Pas de bouton retour : on sort avec « Abandonner » ou « J'ai trouvé ! »
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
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

    // « ● en exploration · 14:32 » à gauche, puis « Abandonner » à droite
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

            // Bouton rose (couleur « bug » de la DA), même hauteur que la pastille à gauche
            Button {
                confirmerAbandon = true
            } label: {
                Text("Abandonner")
                    .font(.footnote.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color("bug"), in: Capsule())
            }
        }
    }

    private var consigne: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("[ \(quete.titre.lowercased()) · environ \(duree) minutes ]")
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

    // Toujours actif : l'app sert de démo, on doit pouvoir valider une quête
    // sans attendre la fin du compte à rebours (choix de l'équipe).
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
        ExplorationView(quete: Quete.exemples()[3], duree: 10, chemin: .constant([]))  // « Prends la 3e rue à gauche »
    }
    .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self], inMemory: true)
}
