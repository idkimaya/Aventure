//
//  PrincipeView.swift
//  Aventure
//
//  2e écran de bienvenue : « Trois gestes, pas plus. »
//  Les blocs apparaissent un par un (glissement vers le haut + fondu),
//  puis la barre 80 / 20 se remplit.
//

import SwiftUI

struct PrincipeView: View {
    // Ce qui se passe quand on touche « Continuer » (ParcoursBienvenue ferme tout)
    var continuer: () -> Void = {}

    // Combien de blocs sont déjà apparus (0 = aucun, 6 = tous)
    @State private var etapesVisibles = 0

    // Réglage iPhone « Réduire les animations » : tout s'affiche d'un coup
    @Environment(\.accessibilityReduceMotion) private var reduireAnimations

    // Les trois gestes (textes adaptés à l'app : 2 quêtes par semaine, à pied ou sur place)
    private let gestes = [
        (numero: "01", titre: "Choisis ta quête",
         texte: "Une quête spatiale ou cognitive, deux par semaine."),
        (numero: "02", titre: "Fais le détour",
         texte: "Sors un peu de ton trajet habituel, ou casse une petite habitude."),
        (numero: "03", titre: "Garde le souvenir",
         texte: "Une photo, quelques mots : ton carnet se remplit."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Trois gestes, pas plus.")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 60)
                .padding(.bottom, 6)
                .apparition(etape: 1, visibles: etapesVisibles)

            ForEach(Array(gestes.enumerated()), id: \.offset) { index, geste in
                CarteGeste(numero: geste.numero, titre: geste.titre, texte: geste.texte)
                    .apparition(etape: index + 2, visibles: etapesVisibles)
            }

            CarteRegle8020(remplie: etapesVisibles >= 5)
                .apparition(etape: 5, visibles: etapesVisibles)

            Spacer(minLength: 24)

            Button(action: continuer) {
                Text("Continuer")
                    .font(.headline)
                    .foregroundStyle(.fondGlitch)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.menthe, in: Capsule())
            }
            .padding(.bottom, 8)
            .apparition(etape: 6, visibles: etapesVisibles)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fondAvecGlitch()
        // Les blocs arrivent l'un après l'autre, toutes les 0,18 s
        .task {
            if reduireAnimations {
                etapesVisibles = 6
                return
            }
            for etape in 1...6 {
                try? await Task.sleep(for: .milliseconds(etape == 1 ? 250 : 180))
                withAnimation(.spring(response: 0.55, dampingFraction: 0.85)) {
                    etapesVisibles = etape
                }
            }
        }
    }
}

// MARK: - Les morceaux

// Une carte « 01 · Choisis ta quête » (même style que les cartes de quête)
private struct CarteGeste: View {
    let numero: String
    let titre: String
    let texte: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(numero)
                .font(.footnote.monospaced())
                .foregroundStyle(.menthe)
            VStack(alignment: .leading, spacing: 4) {
                Text(titre)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(texte)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.1)))
    }
}

// La carte « [ la règle 80/20 ] » : la barre se remplit quand la carte apparaît
private struct CarteRegle8020: View {
    let remplie: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("[ la règle 80/20 ]")
                .font(.footnote.monospaced())
                .foregroundStyle(.menthe)

            // 80 % gris (les repères) puis 20 % menthe (l'exploration)
            GeometryReader { geo in
                let espace: CGFloat = 6
                let largeur = geo.size.width - espace
                HStack(spacing: espace) {
                    Capsule()
                        .fill(.white.opacity(0.2))
                        .frame(width: largeur * 0.8)
                        .scaleEffect(x: remplie ? 1 : 0, anchor: .leading)
                        .animation(.easeOut(duration: 0.6), value: remplie)
                    Capsule()
                        .fill(.menthe)
                        .frame(width: largeur * 0.2)
                        .scaleEffect(x: remplie ? 1 : 0, anchor: .leading)
                        .animation(.easeOut(duration: 0.4).delay(0.5), value: remplie)
                }
            }
            .frame(height: 8)

            HStack {
                Text("80 % repères")
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Text("20 % exploration")
                    .bold()
                    .foregroundStyle(.menthe)
            }
            .font(.caption)

            Text("2 quêtes par semaine, puis une pause : le repos fait partie de l’aventure.")
                .font(.subheadline)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.1)))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - L'animation d'apparition

private extension View {
    // Invisible et un peu plus bas tant que son tour n'est pas venu,
    // puis remonte en fondu quand `visibles` atteint son `etape`
    func apparition(etape: Int, visibles: Int) -> some View {
        let visible = visibles >= etape
        return self
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 20)
    }
}

#Preview {
    PrincipeView()
}
