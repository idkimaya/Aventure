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
    case exploration(Quete, duree: Int)   // la durée choisie sur l'écran Détail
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

    // Les explications déjà vues (gardées même après avoir fermé l'app) :
    // on ne montre la page d'explication qu'une fois par type de quête
    @AppStorage("explicationSpatialeVue") private var explicationSpatialeVue = false
    @AppStorage("explicationCognitiveVue") private var explicationCognitiveVue = false

    // Le type de quête à expliquer (non nil = la page d'explication est ouverte)
    @State private var typeAExpliquer: TypeQuete?

    // La liste des écrans ouverts par-dessus cette page.
    // La vider = revenir directement ici (ex : « Abandonner »).
    @State private var chemin: [EtapeQuete] = []

    // Le profil de l'utilisateur (il n'y en a qu'un)
    private var aventurier: Aventurier? { aventuriers.first }

    // Les 2 quêtes de la semaine = celles du niveau de l'aventurier.
    // Il n'y a des quêtes que jusqu'au niveau 5 (alors qu'il y a 10 titres) :
    // au-delà, on repart au début (niveau 6 → quêtes du niveau 1, 7 → 2…),
    // sinon la page restait vide et l'app était bloquée pour toujours.
    private var quetesDeLaSemaine: [Quete] {
        let niveau = aventurier?.niveau ?? 1
        let dernierNiveau = max(quetes.map(\.niveau).max() ?? 1, 1)
        let niveauDesQuetes = (niveau - 1) % dernierNiveau + 1
        let duNiveau = quetes.filter { $0.niveau == niveauDesQuetes }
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

    var body: some View {
        NavigationStack(path: $chemin) {
            // La page se redessine toute seule lundi à 9 h : l'écran repos laisse
            // alors la place aux nouvelles quêtes, même si l'app est restée ouverte
            TimelineView(.explicit([Quete.prochainRenouvellement()])) { _ in
                if semaineTerminee {
                    // Les 2 glitchs de la semaine sont faits : écran repos de Litan
                    AccueilReposView()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            enTete
                            if let aventurier { BarreNiveau(aventurier: aventurier) }
                            cartes
                            messageRenouvellement
                            boutonDemarrer
                        }
                        .padding(20)
                    }
                    .fondAvecGlitch()
                }
            }
            // La tab bar n'est pas posée ici : RootView la dessine une seule fois pour toute l'app.
            // Le titre sert au bouton retour de l'écran Détail (« ‹ Quête du jour »),
            // mais la barre du haut reste cachée sur cette page
            .navigationTitle("Quête du jour")
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: EtapeQuete.self) { etape in
                Group {
                    switch etape {
                    case .detail(let quete):
                        QueteDetailView(quete: quete, chemin: $chemin)
                    case .exploration(let quete, let duree):
                        ExplorationView(quete: quete, duree: duree, chemin: $chemin)
                    case .bienJoue(let quete):
                        BienJoueView(quete: quete, chemin: $chemin)
                    }
                }
                // Les écrans poussés ne sont pas cachés par la tab bar
                .placePourTabBar()
            }
        }
        .tint(Color("menthe"))  // bouton retour en vert menthe
        // La page « C'est quoi, une quête spatiale / cognitive ? »
        .sheet(item: $typeAExpliquer) { type in
            ExplicationTypeQueteView(type: type)
        }
        // Au lancement, et dès que la base se vide (« Supprimer mon compte ») :
        // la page reste en vie quand on change d'onglet, donc .task seul ne suffirait pas
        .task(id: quetes.isEmpty || aventuriers.isEmpty) { remplirSiVide() }
    }

    // MARK: - Les morceaux de la page

    private var enTete: some View {
        VStack(alignment: .leading, spacing: 8) {
            TitreGlitch(texte: "Quête du jour")
            Text("Une quête spatiale et une quête cognitive par semaine. Choisis celle qui t'appelle.")
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    private var cartes: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(quetesDeLaSemaine) { quete in
                CarteQueteView(quete: quete,
                               estSelectionnee: quete == queteChoisie && !quete.faiteCetteSemaine)
                    .onTapGesture {
                        // Une quête déjà faite cette semaine ne peut pas être choisie
                        guard !quete.faiteCetteSemaine else { return }
                        queteChoisie = quete
                        // 1re fois sur ce type de quête : on explique ce que c'est
                        if !explicationDejaVue(quete.type) {
                            marquerExplicationVue(quete.type)
                            typeAExpliquer = quete.type
                        }
                    }
            }
        }
    }

    private var messageRenouvellement: some View {
        Label("Les quêtes se renouvellent lundi à 9 h.", systemImage: "lock")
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

    // MARK: - Explication des types de quête

    private func explicationDejaVue(_ type: TypeQuete) -> Bool {
        switch type {
        case .spatiale:  return explicationSpatialeVue
        case .cognitive: return explicationCognitiveVue
        }
    }

    private func marquerExplicationVue(_ type: TypeQuete) {
        switch type {
        case .spatiale:  explicationSpatialeVue = true
        case .cognitive: explicationCognitiveVue = true
        }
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
