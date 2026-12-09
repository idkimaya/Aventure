//
//  AventureApp.swift
//  Aventure
//
//  Created by apprenant84 on 27/11/2026.
//

import SwiftUI
import SwiftData

@main
struct AventureApp: App {
    // La base SwiftData de l'app, avec tous les modèles
    let container = try! ModelContainer(for: Quete.self, Aventurier.self, Souvenir.self)

    // false = l'introduction n'a pas encore été vue sur ce téléphone.
    // Gardé dans UserDefaults : l'introduction ne se montre qu'une fois par installation.
    // (On passera en @State après les tests : l'intro se rejouerait à chaque lancement.)
    @AppStorage("introductionTerminee") private var introductionTerminee = false

    init() {
        // Au premier lancement, la base est vide : on y met les souvenirs d'exemple
        Souvenir.chargerExemples(dans: container.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            // Première fois : l'introduction (Bienvenue → Présentation).
            // Ensuite : directement l'app, onglet Quête.
            if introductionTerminee {
                RootView()
            } else {
                BienvenueView(actionTerminer: { introductionTerminee = true })
            }
        }
        .modelContainer(container)
    }
}
