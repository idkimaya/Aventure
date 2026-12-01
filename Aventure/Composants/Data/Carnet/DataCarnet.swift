import Foundation
import CoreLocation

struct Souvenir: Identifiable, Codable, Hashable {
    let id: UUID
    var titre: String
    var ville: String
    var latitude: Double
    var longitude: Double

    init(id: UUID = UUID(), titre: String, ville: String, latitude: Double, longitude: Double) {
        self.id = id
        self.titre = titre
        self.ville = ville
        self.latitude = latitude
        self.longitude = longitude
    }

    var coordonnee: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

let exemplesSouvenirs: [Souvenir] = [
    Souvenir(titre: "La boulangerie",    ville: "Brive",  latitude: 45.1589, longitude: 1.5331),
    Souvenir(titre: "Le banc du parc",   ville: "Sarlat", latitude: 44.8890, longitude: 1.2166),
    Souvenir(titre: "Le chat du muret",  ville: "Cahors", latitude: 44.4475, longitude: 1.4419),
    Souvenir(titre: "La boîte à livres", ville: "Figeac", latitude: 44.6086, longitude: 2.0317),
]
