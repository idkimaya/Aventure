//
//  QueteModel.swift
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
    var niveau: Int = 1      // la semaine où la quête se débloque (1, 2, 3…)
    var titre: String        // titre court (carte)
    var consigne: String     // texte complet (écran détail)
    var icone: String        // SF Symbol
    var duree: Int           // en minutes
    var energie: Int         // de 1 à 4
    var disponibles: Int

    // Pour l'écran Détail
    var deplacement: String = "À pied"   // « À pied » ou « Sur place »
    var bienfaits: String = ""           // pourquoi c'est bon pour soi
    var materiel: [String] = []          // ce dont on a besoin (vide = rien)
    var conseil: String = ""             // conseil de sécurité (bouclier)

    // Le jour où la quête a été validée (nil = pas encore faite)
    var dateFaite: Date? = nil

    // true si la quête a été validée pendant la semaine en cours
    // (une semaine va du lundi 9 h au lundi suivant 9 h)
    var faiteCetteSemaine: Bool {
        guard let dateFaite else { return false }
        return Quete.memeSemaine(dateFaite, .now)
    }

    // Le prochain renouvellement des quêtes : le prochain lundi à 9 h
    // (si on est lundi à 8 h, c'est aujourd'hui à 9 h ; lundi à 10 h, c'est dans 7 jours)
    static func prochainRenouvellement(apres date: Date = .now) -> Date {
        let calendrier = Calendar(identifier: .gregorian)
        let lundi9h = DateComponents(hour: 9, minute: 0, second: 0, weekday: 2)  // 2 = lundi
        return calendrier.nextDate(after: date, matching: lundi9h, matchingPolicy: .nextTime)
            ?? date.addingTimeInterval(7 * 24 * 3600)
    }

    // Le début de la semaine en cours : le dernier lundi à 9 h
    static func debutDeSemaine(pour date: Date) -> Date {
        let calendrier = Calendar(identifier: .gregorian)
        let prochain = prochainRenouvellement(apres: date)
        return calendrier.date(byAdding: .day, value: -7, to: prochain) ?? prochain
    }

    // Deux dates sont-elles dans la même semaine ? (la semaine commence le lundi à 9 h)
    static func memeSemaine(_ a: Date, _ b: Date) -> Bool {
        debutDeSemaine(pour: a) == debutDeSemaine(pour: b)
    }

    init(type: TypeQuete, niveau: Int, titre: String, consigne: String, icone: String,
         duree: Int, energie: Int, disponibles: Int = 1,
         deplacement: String, bienfaits: String, materiel: [String], conseil: String) {
        self.type = type
        self.niveau = niveau
        self.titre = titre
        self.consigne = consigne
        self.icone = icone
        self.duree = duree
        self.energie = energie
        self.disponibles = disponibles
        self.deplacement = deplacement
        self.bienfaits = bienfaits
        self.materiel = materiel
        self.conseil = conseil
    }

    // Les 10 quêtes, créées au premier lancement.
    // Rangées par difficulté (énergie, puis durée) : niveau 1 = semaine 1, etc.
    static func exemples() -> [Quete] {
        [
            // MARK: - 5 quêtes spatiales
            Quete(type: .spatiale, niveau: 1, titre: "Lève les yeux",
                  consigne: "Repère 5 choses au-dessus de ta tête (toits, branches, enseignes, nids, nuages).",
                  icone: "eye", duree: 5, energie: 1,
                  deplacement: "À pied",
                  bienfaits: "On marche souvent le regard au sol ou sur l'écran. Lever les yeux élargit ton champ de vision, t'ancre dans le moment présent et te fait redécouvrir un lieu que tu croyais connaître.",
                  materiel: [],
                  conseil: "Arrête-toi pour regarder en l'air, surtout près de la route."),
            Quete(type: .spatiale, niveau: 2, titre: "Rentre autrement",
                  consigne: "Rentre par un autre trajet que d'habitude, même s'il est un peu plus long.",
                  icone: "arrow.triangle.branch", duree: 10, energie: 1,
                  deplacement: "À pied",
                  bienfaits: "Sur un trajet habituel, le cerveau passe en pilote automatique. Un nouveau chemin le réveille : tu remarques plus de choses et ta carte mentale du quartier s'agrandit.",
                  materiel: [],
                  conseil: "Choisis un chemin éclairé et fréquenté si tu rentres tard."),
            Quete(type: .spatiale, niveau: 3, titre: "Suis une couleur",
                  consigne: "Choisis une couleur et marche vers chaque objet de cette couleur que tu aperçois.",
                  icone: "paintpalette", duree: 10, energie: 2,
                  deplacement: "À pied",
                  bienfaits: "Chercher une couleur entraîne ton attention et transforme une simple balade en jeu. C'est une façon douce de laisser le hasard choisir ton chemin.",
                  materiel: [],
                  conseil: "Reste attentif à la circulation et respecte les lieux privés."),
            Quete(type: .spatiale, niveau: 4, titre: "Prends la 3e rue à gauche",
                  consigne: "Prends la 3e rue (ou le 3e chemin) à gauche et avance jusqu'à remarquer un détail que tu n'avais jamais vu.",
                  icone: "arrow.turn.up.left", duree: 15, energie: 2,
                  deplacement: "À pied",
                  bienfaits: "Sortir de ton chemin habituel stimule la curiosité et la mémoire. La nouveauté, même toute petite, fait du bien au moral.",
                  materiel: [],
                  conseil: "Reste attentif à la circulation et respecte les lieux privés."),
            Quete(type: .spatiale, niveau: 5, titre: "Pile ou face",
                  consigne: "À chaque croisement, pile tu tournes à gauche, face à droite. Fais 5 croisements, puis reviens.",
                  icone: "circle.lefthalf.filled", duree: 20, energie: 3,
                  deplacement: "À pied",
                  bienfaits: "Laisser une pièce décider t'apprend à lâcher le contrôle. Tu découvres des rues où tu ne serais jamais allé, et tu entraînes ton sens de l'orientation pour revenir.",
                  materiel: ["Une pièce de monnaie"],
                  conseil: "Si une rue te semble peu sûre, relance la pièce."),

            // MARK: - 5 quêtes cognitives
            Quete(type: .cognitive, niveau: 1, titre: "Change de main",
                  consigne: "Fais un geste du quotidien avec ton autre main : te brosser les dents, écrire ton prénom, ouvrir une porte.",
                  icone: "hand.raised", duree: 5, energie: 1,
                  deplacement: "Sur place",
                  bienfaits: "Utiliser ton autre main oblige le cerveau à créer de nouvelles connexions. C'est un petit défi qui casse un automatisme et fait souvent sourire.",
                  materiel: ["Une brosse à dents ou un stylo"],
                  conseil: "Évite les gestes délicats (couteau, objets chauds) avec ta main la moins habile."),
            Quete(type: .cognitive, niveau: 2, titre: "Bonjour d'ailleurs",
                  consigne: "Apprends à dire bonjour et merci dans une langue que tu ne connais pas, et utilise-les aujourd'hui.",
                  icone: "globe", duree: 10, energie: 1,
                  deplacement: "Sur place",
                  bienfaits: "Apprendre quelques mots d'une autre langue ouvre l'esprit et crée des liens. Les utiliser pour de vrai ancre la nouveauté dans ta journée.",
                  materiel: ["Un dictionnaire, un livre ou une personne qui parle la langue"],
                  conseil: "Reste bienveillant : le but est de partager, pas de se moquer d'un accent."),
            Quete(type: .cognitive, niveau: 3, titre: "Fais un nœud",
                  consigne: "Apprends un nœud (nœud de chaise ou nœud plat) avec un lacet ou une ficelle.",
                  icone: "link", duree: 10, energie: 2,
                  deplacement: "Sur place",
                  bienfaits: "Apprendre un geste avec les mains développe la patience et la coordination. Un savoir-faire concret et utile, qui reste pour la vie.",
                  materiel: ["Un lacet ou une ficelle"],
                  conseil: "Ne serre jamais un nœud autour d'une partie du corps."),
            Quete(type: .cognitive, niveau: 4, titre: "Plan de mémoire",
                  consigne: "Dessine de mémoire le plan de ton trajet habituel, puis va vérifier ce que tu as oublié.",
                  icone: "map", duree: 15, energie: 2,
                  deplacement: "À pied",
                  bienfaits: "Dessiner de mémoire révèle tout ce que l'on ne voit plus à force d'habitude. Aller vérifier entraîne ta mémoire spatiale et ton sens de l'observation.",
                  materiel: ["Une feuille", "Un crayon"],
                  conseil: "Pendant la vérification, range ta feuille pour traverser la rue."),
            Quete(type: .cognitive, niveau: 5, titre: "Trouve le nord",
                  consigne: "Sans téléphone : plante un bâton, marque le bout de son ombre, attends 15 minutes et marque-le à nouveau. La ligne entre les deux marques va de l'ouest vers l'est.",
                  icone: "location.north", duree: 20, energie: 2,
                  deplacement: "Sur place",
                  bienfaits: "Te repérer grâce au soleil te reconnecte à la nature et te rend moins dépendant du téléphone. Tu comprends aussi comment le soleil se déplace dans le ciel.",
                  materiel: ["Un bâton", "Deux petits cailloux pour marquer l'ombre", "Une journée ensoleillée"],
                  conseil: "Ne regarde jamais le soleil directement.")
        ]
    }
}
