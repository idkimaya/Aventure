//
//  MusiqueDeRepos.swift
//  Aventure
//
//  La musique de repos, pour toute l'app. Elle est posée sur RootView (invisible),
//  et pas sur l'écran repos : sinon elle s'arrêterait dès qu'on change d'onglet.
//
//  Elle joue tant que les 2 quêtes de la semaine sont faites (période de repos),
//  sur tous les onglets et même téléphone verrouillé. Elle s'arrête quand on coupe
//  le son (bouton en haut de l'écran repos) ou au renouvellement du lundi 9 h.
//

import SwiftUI
import SwiftData

struct MusiqueDeRepos: View {
    @Query private var quetes: [Quete]

    // Le même réglage que le bouton son de l'écran repos (AccueilReposView)
    @AppStorage("musiqueReposActive") private var musiqueActive = true

    // enArrierePlan : la musique continue quand le téléphone est verrouillé
    @State private var musique = LecteurMusique(fichier: "MusiqueRepos", enArrierePlan: true)

    var body: some View {
        // Se réévalue tout seul lundi à 9 h : la période de repos se termine
        // (on lit l'heure actuelle, pas contexte.date : avant lundi, contexte.date
        // vaut déjà « lundi 9 h », et la musique ne se lancerait jamais)
        TimelineView(.explicit([Quete.prochainRenouvellement()])) { _ in
            Color.clear
                .onChange(of: doitJouer(a: .now), initial: true) { _, joue in
                    if joue { musique.jouer() } else { musique.arreter() }
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // En repos (2 quêtes faites cette semaine) et son activé
    private func doitJouer(a date: Date) -> Bool {
        let faites = quetes.filter { quete in
            guard let dateFaite = quete.dateFaite else { return false }
            return Quete.memeSemaine(dateFaite, date)
        }
        return musiqueActive && faites.count >= 2
    }
}
