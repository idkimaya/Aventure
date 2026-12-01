//
//  TestQueteModel.swift
//  Aventure
//
//  Created by apprenant84 on 30/11/2026.
//

import Foundation
import SwiftData

// Les deux types de quêtes
enum TypeQuete: String, Codable {
    case spatiale
    case cognitive

    var description: String {
        switch self {
        case .spatiale:  return "Explorer un lieu inconnu, juste à côté de chez soi."
        case .cognitive: return "Briser un automatisme, apprendre quelque chose de neuf."
        }
    }
}

@Model
class Quete {
    var type: TypeQuete
    var titre: String        // titre court (carte)
    var consigne: String     // texte complet (écran détail)
    var icone: String        // SF Symbol
    var duree: Int           // en minutes
    var energie: Int         // de 1 à 4
    var disponibles: Int

    init(type: TypeQuete, titre: String, consigne: String, icone: String,
         duree: Int, energie: Int, disponibles: Int = 1) {
        self.type = type
        self.titre = titre
        self.consigne = consigne
        self.icone = icone
        self.duree = duree
        self.energie = energie
        self.disponibles = disponibles
    }

    // Les 10 quêtes, créées au premier lancement
    static func exemples() -> [Quete] {
        [
            // MARK: - 5 quêtes spatiales
            Quete(type: .spatiale, titre: "Prends la 3e rue à gauche",
                  consigne: "Prends la 3e rue (ou le 3e chemin) à gauche et avance jusqu'à remarquer un détail que tu n'avais jamais vu.",
                  icone: "arrow.turn.up.left", duree: 15, energie: 2),
            Quete(type: .spatiale, titre: "Rentre autrement",
                  consigne: "Rentre par un autre trajet que d'habitude, même s'il est un peu plus long.",
                  icone: "arrow.triangle.branch", duree: 10, energie: 1),
            Quete(type: .spatiale, titre: "Pile ou face",
                  consigne: "À chaque croisement, pile tu tournes à gauche, face à droite. Fais 5 croisements, puis reviens.",
                  icone: "circle.lefthalf.filled", duree: 20, energie: 3),
            Quete(type: .spatiale, titre: "Suis une couleur",
                  consigne: "Choisis une couleur et marche vers chaque objet de cette couleur que tu aperçois.",
                  icone: "paintpalette", duree: 10, energie: 2),
            Quete(type: .spatiale, titre: "Lève les yeux",
                  consigne: "Repère 5 choses au-dessus de ta tête (toits, branches, enseignes, nids, nuages).",
                  icone: "eye", duree: 5, energie: 1),

            // MARK: - 5 quêtes cognitives
            Quete(type: .cognitive, titre: "Change de main",
                  consigne: "Fais un geste du quotidien avec ton autre main : te brosser les dents, écrire ton prénom, ouvrir une porte.",
                  icone: "hand.raised", duree: 5, energie: 1),
            Quete(type: .cognitive, titre: "Plan de mémoire",
                  consigne: "Dessine de mémoire le plan de ton trajet habituel, puis va vérifier ce que tu as oublié.",
                  icone: "map", duree: 15, energie: 2),
            Quete(type: .cognitive, titre: "Bonjour d'ailleurs",
                  consigne: "Apprends à dire bonjour et merci dans une langue que tu ne connais pas, et utilise-les aujourd'hui.",
                  icone: "globe", duree: 10, energie: 1),
            Quete(type: .cognitive, titre: "Trouve le nord",
                  consigne: "Sans téléphone : plante un bâton, marque le bout de son ombre, attends 15 minutes et marque-le à nouveau. La ligne entre les deux marques va de l'ouest vers l'est.",
                  icone: "location.north", duree: 20, energie: 2),
            Quete(type: .cognitive, titre: "Fais un nœud",
                  consigne: "Apprends un nœud (nœud de chaise ou nœud plat) avec un lacet ou une ficelle.",
                  icone: "link", duree: 10, energie: 2)
        ]
    }
}
