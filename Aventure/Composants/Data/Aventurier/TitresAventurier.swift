//
//  TitresAventurier.swift
//  Aventure
//
//  Les titres (rangs) de l'aventurier, un par niveau, et la montée de niveau,
//  au même endroit pour toute l'app : la page Recrue (ProgressionView) affiche
//  les titres, et BienJoueView appelle validerUneQuete() quand une quête est finie.
//

import Foundation

extension Aventurier {
    // Les titres dans l'ordre : le 1er pour le niveau 1, le 2e pour le niveau 2…
    static let titres = [
        "Guerrier débutant",
        "Guerrier confirmé",
        "Éclaireur",
        "Pisteur",
        "Explorateur",
        "Baroudeur",
        "Vétéran",
        "Héros",
        "Champion",
        "Légende"
    ]

    // 2 quêtes validées (2 × 0,5) = 1 niveau
    static let quetesParNiveau = 2

    // Le titre d'un niveau. Au-delà du dernier niveau, on reste « Légende ».
    static func titre(pourNiveau niveau: Int) -> String {
        let position = min(max(niveau, 1), titres.count) - 1
        return titres[position]
    }

    // Une quête validée : +1 aventure et une demi-barre (+50 points).
    // Barre pleine → niveau suivant, nouveau titre, et on garde les points en trop.
    func validerUneQuete() {
        aventures += 1
        progression += 0.5
        if progression >= 1 {
            niveau += 1
            progression -= 1
            // Nouveau niveau = nouveau titre (ex : « Guerrier confirmé »)
            rang = Aventurier.titre(pourNiveau: niveau)
        }
    }
}
