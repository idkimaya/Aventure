//
//  DonneesGlitch.swift
//  Aventure
//
//  Created by belgqce; on 01/12/2026.
//

import SwiftData

// Point de départ commun des données pour toute l'équipe
enum DonneesGlitch {

    // ⚠️ La liste de TOUS les modèles SwiftData du projet
    static let modeles: [any PersistentModel.Type] = [
        Quete.self,
        Aventurier.self
    ]

    // Base de l'app (enregistrée sur l'iPhone)
    @MainActor static let principal = creer(enMemoire: false)

    // Base pour les previews (temporaire)
    @MainActor static let apercu = creer(enMemoire: true)

    @MainActor
    static func creer(enMemoire: Bool) -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: enMemoire)
        let container = try! ModelContainer(for: Schema(modeles), configurations: config)
        chargerExemples(context: container.mainContext)
        return container
    }

    // Ajoute les données de départ si la base est vide
    @MainActor
    static func chargerExemples(context: ModelContext) {
        let nombre = (try? context.fetchCount(FetchDescriptor<Quete>())) ?? 0
        if nombre == 0 {
            for quete in Quete.exemples() {
                context.insert(quete)
            }
            context.insert(Aventurier.exemple())
        }
    }
}
