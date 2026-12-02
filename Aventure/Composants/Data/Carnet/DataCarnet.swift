import Foundation
import CoreLocation

struct Souvenir: Identifiable, Codable, Hashable {
    var id = UUID()
    var titre: String
    var ville: String
    var latitude: Double
    var longitude: Double
    var icone: String
    var photo: String          // nom de l'image dans Assets
    var description: String

    var coordonnee: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

let exemplesSouvenirs: [Souvenir] = [
    Souvenir(titre: "La boulangerie", ville: "Brive",
             latitude: 45.1589, longitude: 1.5331, icone: "storefront", photo: "photoBoulangerie",
             description: "3 novembre. Ça fait des mois que je passe devant cette rue sans jamais y entrer. Aujourd'hui, j'ai tourné à gauche au lieu de tout droit. Une toute petite boulangerie, une sonnette au-dessus de la porte, une odeur de pain chaud. La dame m'a donné le croûton du bout « pour goûter ». Je l'ai mangé en marchant, comme quand j'étais petite."),
    Souvenir(titre: "Le banc du parc", ville: "Sarlat",
             latitude: 44.8890, longitude: 1.2166, icone: "tree", photo: "photoBanc",
             description: "10 novembre. Je me suis assise sur un banc sous les platanes. Pas de téléphone, pas de musique, rien. Juste des feuilles qui tombaient et un vieux monsieur qui lançait du pain aux pigeons. Dix minutes. Je crois que ça faisait des semaines que je ne m'étais pas assise sans rien faire. C'était bizarre. Et puis c'était bien."),
    Souvenir(titre: "Le chat du muret", ville: "Cahors",
             latitude: 44.4475, longitude: 1.4419, icone: "cat", photo: "photoChat",
             description: "14 novembre. Il m'attendait. Enfin, c'est ce que j'ai décidé. Un gros chat roux, allongé sur un muret de pierre comme s'il en était le propriétaire. Il m'a regardée longtemps, puis il a tendu la tête pour que je le caresse. Trente secondes, et il est parti sans se retourner. Je l'ai appelé Pixel. J'espère le revoir."),
    Souvenir(titre: "La boîte à livres", ville: "Figeac",
             latitude: 44.6086, longitude: 2.0317, icone: "book", photo: "photoLivres",
             description: "20 novembre. Une boîte à livres au coin de la place. J'ai ouvert la petite porte un peu comme on ouvre un coffre au trésor. J'ai pris un roman abîmé, avec un mot écrit au crayon sur la première page : « Pour la personne suivante ». Je le lis ce soir. La prochaine fois, c'est moi qui laisserai un livre, et un mot."),
]
