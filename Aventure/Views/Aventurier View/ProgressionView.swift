//
//  ProgressionView.swift
//  Aventure
//
//  Created by Apprenant 109 on 07/12/2026.
//

import SwiftUI
import SwiftData

struct ProgressionView: View {
    // Le badge montré en grand (nil = aucun).
    // On passe le niveau directement à la feuille : sinon elle peut garder l'ancien numéro
    // et ouvrir le badge 1 quand on touche le niveau 3.
    @State private var badgeAffiche: BadgeAffiche?

    // Le niveau qu'on vient d'atteindre (nil = pas d'écran « Bien joué ! »).
    // Dès qu'il a une valeur, l'écran NiveauSuperieurView s'ouvre.
    @State private var niveauAtteint: BadgeAffiche?

    // Le profil de l'utilisateur (le même que sur la page Quête)
    @Query private var aventuriers: [Aventurier]

    // La base SwiftData, pour enregistrer après le bouton de test
    @Environment(\.modelContext) private var contexte

    // Tout vient du profil. S'il n'existe pas encore, on montre le niveau 1.
    var niveau: Int { aventuriers.first?.niveau ?? 1 }
    var rang: String { aventuriers.first?.rang ?? Aventurier.titre(pourNiveau: niveau) }
    var progression: Double { aventuriers.first?.progression ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 20) {
                // Le logo du badge obtenu (l'anneau + le bouclier, découpés dans l'image du badge).
                // Après le niveau 10, on garde le logo du niveau 10 (« Légende »).
                Image("logoNiveau\(min(niveau, Aventurier.titres.count))")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.menthe, lineWidth: 2))
                    .accessibilityHidden(true)

                // Le titre en glitch : le rang actuel (change à chaque niveau).
                // Pas de « Niveau 4 » ici : il est déjà dans le logo et dans la barre en dessous.
                TitreGlitch(texte: rang)
            }

            // La même barre d'expérience que sur la page Quête (dynamique)
            if let aventurier = aventuriers.first {
                BarreNiveau(aventurier: aventurier)
            }

            HStack {
                Text("Tes récompenses")
                    .font(.headline)
                Spacer()
                #if DEBUG
                // BOUTON DE TEST (discret) : fait comme si on avait validé une quête,
                // pour voir la barre monter et les niveaux se débloquer.
                // « #if DEBUG » = il n'existe que quand on lance depuis Xcode,
                // il disparaît tout seul de la version finale de l'app.
                Button("+1 quête") {
                    let niveauAvant = niveau
                    aventuriers.first?.validerUneQuete()
                    try? contexte.save()
                    // On vient de passer un niveau : on ouvre l'écran « Bien joué ! »
                    if niveau > niveauAvant {
                        niveauAtteint = BadgeAffiche(id: niveau)
                    }
                }
                .font(.caption.monospaced())
                .foregroundStyle(.white.opacity(0.3))
                #endif
            }

            ScrollView {
                VStack(spacing: 24) {
                    ForEach(1...Aventurier.titres.count, id: \.self) { niveauRecompense in
                        carteRecompense(niveauRecompense)
                    }
                }
                .padding(1)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal)
        // Fond sombre + quelques bandes de couleur glitch (décoratives)
        .background {
            ZStack {
                Color.fondGlitch.ignoresSafeArea()
                BandesGlitch()
            }
        }
        .sheet(item: $badgeAffiche) { badge in
            Image("badgeNiveau\(badge.id)")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.fondGlitch)
        }
        // L'écran « Bien joué ! » à chaque nouveau niveau (en plein écran)
        .fullScreenCover(item: $niveauAtteint) { atteint in
            NiveauSuperieurView(niveau: atteint.id,
                                aventures: aventuriers.first?.aventures ?? 0)
        }
    }

    // Une carte de récompense : débloquée si on a atteint son niveau, sinon verrouillée
    @ViewBuilder
    func carteRecompense(_ niveauRecompense: Int) -> some View {
        let titre = Aventurier.titre(pourNiveau: niveauRecompense)

        if niveauRecompense > niveau {
            // Pas encore atteint : on dit combien de quêtes il manque
            RecompenseCarteView(niveau: niveauRecompense, titre: titre,
                                sousTitre: texteQuetesRestantes(niveauRecompense), debloque: false)
        } else if badgeExiste(niveauRecompense) {
            // Débloqué, et l'image du badge existe : on peut la voir en grand
            Button {
                badgeAffiche = BadgeAffiche(id: niveauRecompense)
            } label: {
                RecompenseCarteView(niveau: niveauRecompense, titre: titre,
                                    sousTitre: "Touche pour télécharger l'image", debloque: true)
            }
            .buttonStyle(.plain)
        } else {
            // Débloqué, mais l'image n'est pas encore dessinée
            RecompenseCarteView(niveau: niveauRecompense, titre: titre,
                                sousTitre: "Image bientôt disponible", debloque: true,
                                telechargeable: false)
        }
    }

    // « Débloqué dans 3 quêtes » : chaque quête validée donne une demi-barre (0,5)
    func texteQuetesRestantes(_ niveauRecompense: Int) -> String {
        let barresManquantes = Double(niveauRecompense - niveau) - progression
        let quetes = max(1, Int(ceil(barresManquantes * Double(Aventurier.quetesParNiveau))))
        return "Débloqué dans \(quetes) quête\(quetes > 1 ? "s" : "")"
    }

    // true si l'image « badgeNiveau2 », « badgeNiveau3 »… est dans les Assets
    func badgeExiste(_ niveauRecompense: Int) -> Bool {
        UIImage(named: "badgeNiveau\(niveauRecompense)") != nil
    }
}

// Un niveau à afficher : id = son numéro (la feuille a besoin d'un « id »).
// Sert pour le badge en grand ET pour l'écran « Bien joué ! ».
struct BadgeAffiche: Identifiable {
    let id: Int
}

#Preview {
    // Une base en mémoire avec le profil d'exemple, juste pour l'aperçu
    let base = try! ModelContainer(for: Aventurier.self,
                                   configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    base.mainContext.insert(Aventurier.exemple())
    return ProgressionView()
        .modelContainer(base)
}
