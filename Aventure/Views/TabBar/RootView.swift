import SwiftUI
import SwiftData

// MARK: - Les onglets

enum Onglet: String, CaseIterable, Identifiable {
    case quete
    case carnet
    case aventurier

    var id: Self { self }

    var titre: String {
        switch self {
        case .quete:      "Quête"
        case .carnet:     "Carnet"
        case .aventurier: "Aventurier"
        }
    }

    var icone: String {
        switch self {
        case .quete:      "flag"
        case .carnet:     "book.closed"
        case .aventurier: "person"
        }
    }
}

// MARK: - La racine

struct RootView: View {
    @State private var onglet: Onglet = .quete

    // Hors des pages : sans ça, la capsule ne peut pas glisser d'un onglet
    // à l'autre. Une seule identité d'animation pour toute l'app.
    @Namespace private var espaceSelection

    // La hauteur de la barre, mesurée, pour que les écrans poussés lui laissent la place
    @State private var hauteurTabBar: CGFloat = 0

    // true = le clavier est ouvert : la barre se cache, sinon elle remonte
    // avec le clavier et recouvre le texte qu'on est en train d'écrire
    @State private var clavierVisible = false

    // false = l'écran de bienvenue n'a pas encore été vu (premier lancement)
    @AppStorage("bienvenueVue") private var bienvenueVue = false

    var body: some View {
        page
            .environment(\.hauteurTabBar, clavierVisible ? 0 : hauteurTabBar)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !clavierVisible {
                    TabBarView(ongletChoisi: $onglet, espaceSelection: espaceSelection)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                            hauteurTabBar = $0
                        }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                clavierVisible = true
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                clavierVisible = false
            }
            // Après le safeAreaInset, pour couvrir aussi la zone sous la barre.
            .background(Color("fondGlitch").ignoresSafeArea())
            // La musique de repos, ici et pas sur l'écran repos : elle continue
            // quand on change d'onglet (invisible, voir MusiqueDeRepos.swift)
            .background { MusiqueDeRepos() }
            // Une fois pour toute l'app : sheets et barres de navigation restent sombres.
            .preferredColorScheme(.dark)
            // Les écrans de bienvenue, une seule fois : « Continuer » (2e écran) les ferme pour de bon
            .fullScreenCover(isPresented: Binding(get: { !bienvenueVue },
                                                  set: { if !$0 { bienvenueVue = true } })) {
                ParcoursBienvenue { bienvenueVue = true }
            }
    }

    // La barre est posée UNE seule fois, ici, au-dessus de toutes les pages :
    // elle reste visible sur les écrans de détail (qui lui laissent la place
    // avec .placePourTabBar()) et se cache quand le clavier est ouvert.
    //
    // Les 3 pages restent en vie (empilées, seule celle de l'onglet est visible) :
    // avec un simple switch, changer d'onglet détruisait la page, et une quête
    // en cours (chrono, écran « Bien joué ») était perdue en revenant.
    private var page: some View {
        ZStack {
            ForEach(Onglet.allCases) { unOnglet in
                vue(de: unOnglet)
                    .opacity(unOnglet == onglet ? 1 : 0)
                    .allowsHitTesting(unOnglet == onglet)
                    .accessibilityHidden(unOnglet != onglet)
            }
        }
    }

    @ViewBuilder
    private func vue(de unOnglet: Onglet) -> some View {
        switch unOnglet {
        case .quete:      QueteDuJourView(onglet: $onglet, espaceSelection: espaceSelection)
        case .carnet:     RevoirSouvenirsView()
        case .aventurier: AventurierView(onglet: $onglet, espaceSelection: espaceSelection)
        }
    }
}

// MARK: - La place laissée à la barre

// La safeAreaInset ci-dessus ne descend pas jusqu'aux écrans poussés
// dans un NavigationStack (détail d'une quête, page d'un souvenir…) :
// sans rien faire, la barre cache le bas de ces écrans.
// Ces écrans réservent donc eux-mêmes la hauteur de la barre avec .placePourTabBar().
extension EnvironmentValues {
    @Entry var hauteurTabBar: CGFloat = 0
}

private struct PlacePourTabBar: ViewModifier {
    @Environment(\.hauteurTabBar) private var hauteurTabBar

    func body(content: Content) -> some View {
        // + un petit espace, pour que les boutons du bas ne touchent pas la barre
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: hauteurTabBar + 16)
        }
    }
}

extension View {
    // À mettre sur un écran poussé dans un NavigationStack, pour que la tab bar ne cache rien
    func placePourTabBar() -> some View {
        modifier(PlacePourTabBar())
    }
}

// MARK: - La barre

struct TabBarView: View {
    @Binding var ongletChoisi: Onglet
    var espaceSelection: Namespace.ID

    private let margeInterieure: CGFloat = 6
    private let espaceEntreZones: CGFloat = 2

    var body: some View {
        HStack(spacing: espaceEntreZones) {
            ForEach(Onglet.allCases) { onglet in
                bouton(onglet)
            }
        }
        .padding(margeInterieure)
        .background(Color("carteGlitch"), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.08), lineWidth: 1)
                // Sinon le contour capte les taps destinés aux boutons.
                .allowsHitTesting(false)
        }
        .shadow(color: .black.opacity(0.4), radius: 18, y: 8)
        // Portée par la barre seule : la page, elle, change instantanément.
        .animation(.snappy(duration: 0.25), value: ongletChoisi)
        .frame(maxWidth: 360)
        // Le safeAreaInset n'a pas de marge (spacing: 0).
        .padding(.horizontal, 40)
        .padding(.bottom, 4)
    }

    private func bouton(_ onglet: Onglet) -> some View {
        let estActif = onglet == ongletChoisi

        return Button {
            ongletChoisi = onglet
        } label: {
            VStack(spacing: 5) {
                Image(systemName: onglet.icone)
                    .font(.system(size: 18, weight: .semibold))
                Text(onglet.titre)
                    .font(.system(size: 11, weight: .medium))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .foregroundStyle(estActif ? Color("menthe") : .white.opacity(0.45))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background {
                if estActif {
                    Capsule()
                        .fill(.white.opacity(0.12))
                        .matchedGeometryEffect(id: "capsuleSelection",
                                               in: espaceSelection)
                }
            }
            // Toute la zone est cliquable, pas seulement le texte.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(onglet.titre)
        .accessibilityAddTraits(estActif ? [.isSelected] : [])
    }
}

// MARK: - Preview

#Preview("Racine") {
    RootView()
        .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self],
                        inMemory: true)
}

#Preview("Barre seule") {
    @Previewable @State var onglet: Onglet = .quete
    @Previewable @Namespace var espace

    TabBarView(ongletChoisi: $onglet, espaceSelection: espace)
}
