//
//  PresentationView.swift
//  Aventure
//
//  La deuxième page de l'introduction : comment ça marche, en trois gestes,
//  puis la règle 80/20. « Découvrir les quêtes » termine l'introduction
//  et ouvre Quête du jour.
//
//  Textes alignés sur ce que l'app fait vraiment : une quête spatiale et une
//  quête cognitive par semaine, pas 3 quêtes par jour.
//

import SwiftUI
import SwiftData

struct PresentationView: View {
    // Appelé par « Découvrir les quêtes » : l'introduction est finie,
    // l'app affiche alors Quête du jour
    var actionTerminer: () -> Void = {}

    var body: some View {
        ZStack {
            ZStack {
                Color("fondGlitch")
                BandesIntro()
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Trois gestes, pas plus.")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                            .padding(.top, 24)
                            .padding(.bottom, 4)

                        CarteEtape(numero: "01",
                                   titre: "Choisis ta quête",
                                   texte: "Une quête spatiale et une cognitive par semaine, disponibles en même temps.")

                        CarteEtape(numero: "02",
                                   titre: "Dehors ou sur place",
                                   texte: "La spatiale se fait à pied, dehors ; la cognitive se joue sur place, chez toi.")

                        CarteEtape(numero: "03",
                                   titre: "Garde le souvenir",
                                   texte: "Une photo, quelques mots : ton carnet se remplit.")

                        CarteRegle8020()
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                }

                // Le bouton reste collé en bas
                Button {
                    actionTerminer()
                } label: {
                    Text("Découvrir les quêtes")
                        .font(.headline)
                        .foregroundStyle(Color("fondGlitch"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("menthe"), in: Capsule())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: 520)
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 8)
            }
        }
        // Page poussée depuis BienvenueView : pas de barre du haut sur cette page
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Une carte numérotée

private struct CarteEtape: View {
    let numero: String
    let titre: String
    let texte: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(numero)
                .font(.caption.monospaced())
                .foregroundStyle(Color("menthe"))

            Text(titre)
                .font(.headline)
                .foregroundStyle(.white)

            Text(texte)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.55))
                // Le texte peut passer sur plusieurs lignes sans être coupé
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.1))
        }
    }
}

// MARK: - La règle 80 / 20

private struct CarteRegle8020: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("[ la règle 80/20 ]")
                .font(.caption.monospaced())
                .foregroundStyle(Color("menthe"))

            // Barre : 80 % de repères (sombre), 20 % d'exploration (menthe)
            GeometryReader { geo in
                let largeurReperes = geo.size.width * 0.8
                HStack(spacing: 2) {
                    Capsule()
                        .fill(Color("fondGlitch").opacity(0.6))
                        .frame(width: largeurReperes)
                    Capsule()
                        .fill(Color("menthe"))
                }
            }
            .frame(height: 10)

            Image(systemName: "arrow.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity)

            HStack {
                Text("80 % repères")
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Text("20 % exploration")
                    .foregroundStyle(Color("menthe"))
            }
            .font(.footnote)

            Text("2 quêtes par semaine, puis une pause : le repos fait partie de l'aventure.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.1))
        }
    }
}

// MARK: - Les bandes de fond de l'introduction

// Copie privée des bandes de la DA, pour les deux écrans de l'introduction.
// BandesGlitch (le composant partagé) n'est pas modifié : on le laisse tel quel
// pour ne pas changer l'apparence des autres écrans qui l'utilisent.
// Le tracé est identique ; seul le réglage des bandes du haut change.
// (interne au module, et non « private » : BienvenueView s'en sert aussi)
struct BandesIntro: View {
    // false = on masque les deux bandes du haut (elles barreraient « GLITCH », 56 pt)
    var bandesDuHaut: Bool = true

    private let bandes: [(y: Double, x: Double, largeur: Double, couleur: Color)] = [
        (y: 0.018, x: 0.60, largeur: 0.35, couleur: .menthe),
        (y: 0.03, x: 0.70, largeur: 0.18, couleur: .bug),
        (y: 0.14, x: 0.00, largeur: 0.25, couleur: .bug),
        (y: 0.88, x: 0.05, largeur: 0.35, couleur: .menthe),
        (y: 0.895, x: 0.15, largeur: 0.15, couleur: .bug),
        (y: 0.93, x: 0.65, largeur: 0.35, couleur: .menthe),
    ]

    // En dessous de cette hauteur, on ne dessine rien quand on masque le haut
    private var hauteurMinimum: Double { bandesDuHaut ? 0 : 0.10 }

    var body: some View {
        Canvas { context, taille in
            for bande in bandes where bande.y >= hauteurMinimum {
                let rectangle = CGRect(x: bande.x * taille.width,
                                       y: bande.y * taille.height,
                                       width: bande.largeur * taille.width,
                                       height: 3)
                context.fill(Path(rectangle), with: .color(bande.couleur.opacity(0.4)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Aperçu

// Un seul aperçu, et il montre tout le parcours : Bienvenue → Présentation → Quête du jour.
// « Commencer » pousse l'écran de présentation ; « Découvrir les quêtes » applique
// le même mécanisme qu'AventureApp (la variable passe à true, RootView prend la place).
#Preview("Introduction complète") {
    ApercuIntroduction()
        .preferredColorScheme(.dark)
        .modelContainer(BaseApercu.partagee)
}

// Une base en mémoire, remplie avec les données d'exemple, pour les aperçus.
// AventureApp remplit la vraie base dans son init() ; les aperçus, eux, ne
// passent pas par là : sans ça, le Carnet s'affiche vide (« 1 / 0 », aucune carte).
@MainActor
enum BaseApercu {
    static let partagee: ModelContainer = {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: Quete.self, Aventurier.self, Souvenir.self,
                                            configurations: configuration)
        let contexte = container.mainContext
        for quete in Quete.exemples() { contexte.insert(quete) }
        contexte.insert(Aventurier.exemple())
        Souvenir.chargerExemples(dans: contexte)
        return container
    }()
}

// Reproduit le branchement d'AventureApp, mais avec une variable locale :
// l'aperçu ne touche pas au réglage enregistré dans l'app.
// (interne au module, et non « private » : les aperçus de BienvenueView s'en servent aussi)
struct ApercuIntroduction: View {
    @State private var introductionTerminee = false

    var body: some View {
        if introductionTerminee {
            RootView()
        } else {
            BienvenueView(actionTerminer: { introductionTerminee = true })
        }
    }
}
