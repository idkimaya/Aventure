//
//  AventurierViewModel.swift
//  Aventure
//
//  Created by apprenant84 on 03/12/2026.
//

import Foundation

struct Recompense: Identifiable {
    let id: Int  // c'est le niveau
    let titre: String
    let pointsRequis: Int
}

struct AventurierViewModel {
    let aventurier: Aventurier?
    
    private let pointsParAventure = 50
    
    private let pointsParNiveau = 100
    
    let classement = 3 //en dur pr l'instant
    
    let recompenses = [
        Recompense(id: 1, titre: "Guerrier débutant", pointsRequis: 100),
        Recompense(id: 2, titre: "Guerrier confirmé", pointsRequis: 200)
    ]
    
    // les propriete calculer
    var rang: String { aventurier?.rang ?? "Recrue" }
    var niveau: Int { aventurier?.niveau ?? 1 }
    var progression: Double { aventurier?.progression ?? 0 }
    
    private var seuil: Int { niveau * pointsParNiveau }
    
    private var points: Int { Int(progression * Double(seuil)) }
    
    private var aventuresRestantes: Int {
            Int(ceil(Double(seuil - points) / Double(pointsParAventure)))
        }
    
    
    private var aventuresParNiveau: Int { pointsParNiveau / pointsParAventure }
    
    // ce qui va etre repris dans la View
    var titreProgression: String {
            "Tu es à \(aventuresRestantes) aventure\(aventuresRestantes > 1 ? "s" : "") du niveau \(niveau)"
        }
    
    var detailProgression: String {
           "\(points) / \(seuil) pts · puis \(aventuresParNiveau) aventures de plus pour le niveau \(niveau + 1)."
       }
    
    func estVerrouillee(_ recompense: Recompense) -> Bool {
           recompense.id > niveau
       }
    
    func detail(_ recompense: Recompense) -> String {
          if estVerrouillee(recompense) {
              return "À \(recompense.pointsRequis) points (\(recompense.pointsRequis / pointsParAventure) aventures)"
          }
          return "Image à télécharger au niveau \(recompense.id)"
      }
    
}

