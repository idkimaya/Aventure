//
//  AventurierModel.swift
//  Aventure
//
//  Created by apprenant84 on 30/11/2026.
//

import SwiftData

// Le profil de l'utilisateur
@Model
class Aventurier {
    var niveau: Int
    var rang: String
    var aventures: Int
    var progression: Double  // entre 0 et 1

    init(niveau: Int, rang: String, aventures: Int, progression: Double) {
        self.niveau = niveau
        self.rang = rang
        self.aventures = aventures
        self.progression = progression
    }

    // Profil de départ (créé au premier lancement) : niveau 1, barre vide, aucune aventure
    static func exemple() -> Aventurier {
        Aventurier(niveau: 1, rang: Aventurier.titre(pourNiveau: 1), aventures: 0, progression: 0)
    }
}
