//
//  TestAventurierModel.swift
//  Aventure
//
//  Created by apprenant84 on 30/11/2026.
//

import Foundation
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

    // Profil d'exemple (créé au premier lancement)
    static func exemple() -> Aventurier {
        Aventurier(niveau: 1, rang: "Guerrier débutant", aventures: 3, progression: 0.3)
    }
}
