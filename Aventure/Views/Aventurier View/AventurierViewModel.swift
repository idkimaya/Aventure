//
//  AventurierViewModel.swift
//  Aventure
//
//  Created by apprenant84 on 03/12/2026.
//
//  Les textes de progression de l'aventurier.
//  Les règles sont celles de TitresAventurier.swift (validerUneQuete) :
//  une quête = +50 points, 100 points = 1 niveau, et `progression` (0 à 1)
//  est la part de la barre remplie DANS le niveau en cours.
//

import Foundation

struct Recompense: Identifiable {
    let id: Int  // c'est le niveau
    let titre: String
    let pointsRequis: Int  // points cumulés depuis le début pour atteindre ce niveau
}

struct AventurierViewModel {
    let aventurier: Aventurier?

    private let pointsParAventure = 50

    private let pointsParNiveau = 100

    let classement = 3 //en dur pr l'instant

    // Une récompense par titre (les mêmes que la page Classement) :
    // niveau 1 = 0 point, niveau 2 = 100 points, niveau 3 = 200 points…
    var recompenses: [Recompense] {
        Aventurier.titres.indices.map { index in
            Recompense(id: index + 1,
                       titre: Aventurier.titres[index],
                       pointsRequis: index * pointsParNiveau)
        }
    }

    // les propriete calculer
    var rang: String { aventurier?.rang ?? Aventurier.titre(pourNiveau: niveau) }
    var niveau: Int { aventurier?.niveau ?? 1 }
    var progression: Double { aventurier?.progression ?? 0 }

    // Les points gagnés dans le niveau en cours (0, 50…), sur 100
    private var points: Int { Int((progression * Double(pointsParNiveau)).rounded()) }

    // Les points cumulés depuis le début (pour comparer aux récompenses)
    private var pointsTotaux: Int { (niveau - 1) * pointsParNiveau + points }

    private var aventuresRestantes: Int {
        Int(ceil(Double(pointsParNiveau - points) / Double(pointsParAventure)))
    }

    private var aventuresParNiveau: Int { pointsParNiveau / pointsParAventure }

    // ce qui va etre repris dans la View
    var titreProgression: String {
        "Tu es à \(aventuresRestantes) quête\(aventuresRestantes > 1 ? "s" : "") du niveau \(niveau + 1)"
    }

    var detailProgression: String {
        "\(points) / \(pointsParNiveau) pts · puis \(aventuresParNiveau) quêtes de plus pour le niveau \(niveau + 2)."
    }

    func estVerrouillee(_ recompense: Recompense) -> Bool {
        recompense.id > niveau
    }

    func detail(_ recompense: Recompense) -> String {
        if estVerrouillee(recompense) {
            let pointsManquants = recompense.pointsRequis - pointsTotaux
            let quetes = Int(ceil(Double(pointsManquants) / Double(pointsParAventure)))
            return "À \(recompense.pointsRequis) points (encore \(quetes) quête\(quetes > 1 ? "s" : ""))"
        }
        return "Image à télécharger au niveau \(recompense.id)"
    }
}
