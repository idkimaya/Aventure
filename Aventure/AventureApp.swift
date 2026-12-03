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

    init() {
        // Au premier lancement, la base est vide : on y met les souvenirs d'exemple
        Souvenir.chargerExemples(dans: container.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
