import Foundation
import CoreLocation
import SwiftData
import SwiftUI

// Un souvenir du carnet, enregistré sur le téléphone avec SwiftData
@Model
class Souvenir {
    var titre: String
    var ville: String
    var date: Date
    var latitude: Double
    var longitude: Double
    var icone: String
    var photo: String          // nom de l'image dans Assets
    var texte: String          // le texte du souvenir (c'est lui que l'utilisateur complète)

    // La photo choisie par l'utilisateur dans sa galerie (nil = pas encore choisie).
    // .externalStorage : SwiftData range l'image dans un fichier à part, pas dans la base.
    @Attribute(.externalStorage) var photoChoisie: Data? = nil

    // L'image à afficher : la photo choisie si elle existe, sinon celle des Assets
    var image: Image {
        if let photoChoisie, let imageChoisie = UIImage(data: photoChoisie) {
            return Image(uiImage: imageChoisie)
        }
        return Image(photo)
    }

    // L'icône montrée à la place de la photo, la même pour tous les souvenirs sans photo
    static let iconeSansPhoto = "photo"

    // true = le souvenir a une photo (choisie ou dans les Assets)
    var aUnePhoto: Bool {
        photoChoisie != nil || !photo.isEmpty
    }

    // Calculée à partir de latitude et longitude (pas enregistrée)
    var coordonnee: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    // La date en français, ex. « 3 novembre »
    var dateTexte: String {
        date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "fr_FR")))
    }

    init(titre: String, ville: String, date: Date, latitude: Double, longitude: Double,
         icone: String, photo: String, texte: String) {
        self.titre = titre
        self.ville = ville
        self.date = date
        self.latitude = latitude
        self.longitude = longitude
        self.icone = icone
        self.photo = photo
        self.texte = texte
    }
}

// Raccourci pour écrire une date à la main : jour(3, 11) = 3 novembre 2026.
// Swift ne permet pas d'écrire une date directement, il faut passer par le calendrier.
// À utiliser seulement pour les souvenirs d'exemple ci-dessous.
// Elle NE sert PAS quand l'utilisateur crée un souvenir : là, on mettra date: .now
// (ou la date choisie dans un DatePicker). On pourra la supprimer avec les exemples.
// `?? .now` : si la date est invalide (ex. 31 février), on prend aujourd'hui au lieu de planter.
private func jour(_ jour: Int, _ mois: Int) -> Date {
    Calendar.current.date(from: DateComponents(year: 2026, month: mois, day: jour)) ?? .now
}

extension Souvenir {

    // Les 4 souvenirs d'exemple (de nouveaux objets à chaque appel)
    static func exemples() -> [Souvenir] { [
    Souvenir(titre: "La boulangerie", ville: "Brive", date: jour(3, 11),
             latitude: 45.1589, longitude: 1.5331, icone: "storefront", photo: "photoBoulangerie",
             texte: "Ça fait des mois que je passe devant cette rue sans jamais y entrer. Aujourd'hui, j'ai tourné à gauche au lieu de tout droit. Une toute petite boulangerie, une sonnette au-dessus de la porte, une odeur de pain chaud. La dame m'a donné le croûton du bout « pour goûter ». Je l'ai mangé en marchant, comme quand j'étais petite."),
    Souvenir(titre: "Le banc du parc", ville: "Sarlat", date: jour(10, 11),
             latitude: 44.8890, longitude: 1.2166, icone: "tree", photo: "photoBanc",
             texte: "Je me suis assise sur un banc sous les platanes. Pas de téléphone, pas de musique, rien. Juste des feuilles qui tombaient et un vieux monsieur qui lançait du pain aux pigeons. Dix minutes. Je crois que ça faisait des semaines que je ne m'étais pas assise sans rien faire. C'était bizarre. Et puis c'était bien."),
    Souvenir(titre: "Le chat du muret", ville: "Cahors", date: jour(14, 11),
             latitude: 44.4475, longitude: 1.4419, icone: "cat", photo: "photoChat",
             texte: "Il m'attendait. Enfin, c'est ce que j'ai décidé. Un gros chat roux, allongé sur un muret de pierre comme s'il en était le propriétaire. Il m'a regardée longtemps, puis il a tendu la tête pour que je le caresse. Trente secondes, et il est parti sans se retourner. Je l'ai appelé Pixel. J'espère le revoir."),
    Souvenir(titre: "La boîte à livres", ville: "Figeac", date: jour(20, 11),
             latitude: 44.6086, longitude: 2.0317, icone: "book", photo: "photoLivres",
             texte: "Une boîte à livres au coin de la place. J'ai ouvert la petite porte un peu comme on ouvre un coffre au trésor. J'ai pris un roman abîmé, avec un mot écrit au crayon sur la première page : « Pour la personne suivante ». Je le lis ce soir. La prochaine fois, c'est moi qui laisserai un livre, et un mot."),
    Souvenir(titre: "Chat", ville: "Paris", date: jour(2, 2),
             latitude: 45.6086, longitude: 3.0317, icone: "book", photo: "",
             texte: "J'ai vu un chat à paris c'est trop bien ;)"),
] }

    // Ajoute les exemples dans la base, une seule fois dans la vie de l'app
    // (au tout premier lancement). Sans ce drapeau, les exemples reviendraient
    // après « Supprimer mon compte », dès que la base est vide.
    static func chargerExemples(dans context: ModelContext,
                                reglages: UserDefaults = .standard) {
        let cle = "souvenirsExemplesCharges"
        guard !reglages.bool(forKey: cle) else { return }
        let nombre = (try? context.fetchCount(FetchDescriptor<Souvenir>())) ?? 0
        if nombre == 0 {
            for souvenir in exemples() {
                context.insert(souvenir)
            }
        }
        reglages.set(true, forKey: cle)
    }

    // Une base temporaire (en mémoire) remplie avec les exemples, pour les #Preview
    @MainActor static let apercu: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: Souvenir.self, configurations: config)
        // Directement, sans le drapeau « une seule fois » : l'aperçu doit toujours avoir ses exemples
        for souvenir in exemples() {
            container.mainContext.insert(souvenir)
        }
        return container
    }()
}
