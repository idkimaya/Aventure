//
//  QueteDuJourView.swift
//  Aventure
//
//  Page parent du parcours Quête : la quête spatiale et la quête cognitive
//  de la semaine. On en choisit une, puis « Démarrer le glitch ».
//

import SwiftUI
import SwiftData

// Les écrans du parcours Quête, dans l'ordre où on les ouvre
enum EtapeQuete: Hashable {
    case detail(Quete)
    case exploration(Quete)
    case bienJoue(Quete)
}

struct QueteDuJourView: View {
    // La tab bar : l'onglet courant et l'identité d'animation partagée
    @Binding var onglet: Onglet
    var espaceSelection: Namespace.ID

    @Environment(\.modelContext) private var contexte
    @Query private var quetes: [Quete]
    @Query private var aventuriers: [Aventurier]

    // La quête choisie (entourée en vert)
    @State private var queteChoisie: Quete?

    // La liste des écrans ouverts par-dessus cette page.
    // La vider = revenir directement ici (ex : « Abandonner »).
    @State private var chemin: [EtapeQuete] = []

    // Le profil de l'utilisateur (il n'y en a qu'un)
    private var aventurier: Aventurier? { aventuriers.first }

    // Les 2 quêtes de la semaine = celles du niveau de l'aventurier
    private var quetesDeLaSemaine: [Quete] {
        let niveau = aventurier?.niveau ?? 1
        let duNiveau = quetes.filter { $0.niveau == niveau }
        // la spatiale à gauche, la cognitive à droite
        return duNiveau.sorted { $0.type == .spatiale && $1.type == .cognitive }
    }

    // Les 2 quêtes de la semaine sont faites → pause jusqu'à lundi
    private var semaineTerminee: Bool {
        quetes.filter(\.faiteCetteSemaine).count >= 2
    }

    // On peut démarrer si une quête est choisie et pas encore faite
    private var peutDemarrer: Bool {
        guard let queteChoisie else { return false }
        return !queteChoisie.faiteCetteSemaine
    }

    // La date du jour, ex : « [ mercredi 2 déc. ] »
    private var dateDuJour: String {
        Date.now.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)
            .locale(Locale(identifier: "fr_FR")))
    }

    var body: some View {
        NavigationStack(path: $chemin) {
            Group {
                if semaineTerminee {
                    // Les 2 glitchs de la semaine sont faits : écran repos de Litan
                    AccueilReposView()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            enTete
                            if let aventurier { barreProfil(aventurier) }
                            cartes
                            messageRenouvellement
                            boutonDemarrer
                        }
                        .padding(20)
                    }
                    .background(Color("fondGlitch"))
                }
            }
            // La barre est posée sur la page d'accueil du parcours seulement :
            // dans le NavigationStack, donc absente des écrans poussés par-dessus.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                TabBarView(ongletChoisi: $onglet, espaceSelection: espaceSelection)
            }
            // Le titre sert au bouton retour de l'écran Détail (« ‹ Quête du jour »),
            // mais la barre du haut reste cachée sur cette page
            .navigationTitle("Quête du jour")
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: EtapeQuete.self) { etape in
                switch etape {
                case .detail(let quete):
                    QueteDetailView(quete: quete, chemin: $chemin)
                case .exploration(let quete):
                    ExplorationView(quete: quete, chemin: $chemin)
                case .bienJoue(let quete):
                    BienJoueView(quete: quete, chemin: $chemin)
                }
            }
        }
        .tint(Color("menthe"))  // bouton retour en vert menthe
        .task { remplirSiVide() }
    }

    // MARK: - Les morceaux de la page

    private var enTete: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("[ \(dateDuJour) ]")
                .font(.footnote.monospaced())
                .foregroundStyle(Color("menthe"))
            Text("Quête du jour")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Une quête spatiale et une quête cognitive par semaine. Choisis celle qui t'appelle.")
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    private func barreProfil(_ aventurier: Aventurier) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Niveau \(aventurier.niveau) · \(aventurier.rang)")
                    .foregroundStyle(.white)
                Spacer()
                Text("\(aventurier.aventures) aventures")
                    .foregroundStyle(Color("menthe"))
            }
            .font(.subheadline)

            ProgressView(value: aventurier.progression)
                .tint(Color("menthe"))
        }
        .padding(14)
        .background(Color("carteGlitch"), in: RoundedRectangle(cornerRadius: 14))
    }

    private var cartes: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(quetesDeLaSemaine) { quete in
                CarteQueteView(quete: quete,
                               estSelectionnee: quete == queteChoisie && !quete.faiteCetteSemaine)
                    .onTapGesture {
                        // Une quête déjà faite cette semaine ne peut pas être choisie
                        if !quete.faiteCetteSemaine { queteChoisie = quete }
                    }
            }
        }
    }

    private var messageRenouvellement: some View {
        Label("Les quêtes se renouvellent lundi.", systemImage: "lock")
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [4]))
            }
    }

    private var boutonDemarrer: some View {
        Button {
            if let queteChoisie, peutDemarrer { chemin.append(.detail(queteChoisie)) }
        } label: {
            Text("Démarrer le glitch")
                .font(.headline)
                .foregroundStyle(Color("fondGlitch"))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color("menthe"), in: Capsule())
        }
        // Grisé tant qu'aucune quête (pas encore faite) n'est choisie
        .disabled(!peutDemarrer)
        .opacity(peutDemarrer ? 1 : 0.4)
    }

    // MARK: - Données

    // Au premier lancement, la base est vide : on y met les quêtes et le profil d'exemple
    private func remplirSiVide() {
        if quetes.isEmpty {
            for quete in Quete.exemples() { contexte.insert(quete) }
        }
        if aventuriers.isEmpty {
            contexte.insert(Aventurier.exemple())
        }
    }
}

#Preview {
    @Previewable @State var onglet: Onglet = .quete
    @Previewable @Namespace var espace

    QueteDuJourView(onglet: $onglet, espaceSelection: espace)
        .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self], inMemory: true)
}
