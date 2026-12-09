//
//  BienvenueView.swift
//  Aventure
//
//  Created by Tiina on 02/12/2026.
//
//  L'écran de bienvenue, affiché au tout premier lancement (voir RootView).
//  Le logo GLITCH, une petite illustration (de la maison au drapeau),
//  le message, et le bouton « Commencer ».
//

import SwiftUI

struct BienvenueView: View {
    // Ce qui se passe quand on touche « Commencer » (ParcoursBienvenue passe à PrincipeView)
    var commencer: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            logo
                .padding(.top, 40)

            Text("[ l’aventure au quotidien ]")
                .font(.footnote.monospaced())
                .foregroundStyle(.menthe)
                .padding(.top, 12)

            CheminAventure()
                .frame(height: 170)
                .padding(.top, 32)

            Text("Plante ta routine.")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 32)

            // « Chaque semaine, deux » et pas « Chaque jour, une » :
            // l'app propose 2 quêtes par semaine (voir QueteDuJourView)
            Text("Chaque semaine, deux petites aventures à quelques minutes de chez toi. 80 % de repères, 20 % de détour.")
                .foregroundStyle(.white.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)

            Spacer(minLength: 24)

            // Le même bouton que « Démarrer le glitch » ou « Je relève le défi »
            Button(action: commencer) {
                Text("Commencer")
                    .font(.headline)
                    .foregroundStyle(.fondGlitch)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.menthe, in: Capsule())
            }

            Text("Pas besoin de compte pour essayer.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .padding(.bottom, 8)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fondAvecGlitch()
    }

    // GLITCH en blanc, avec une copie rose à gauche et une menthe à droite.
    // Le seul titre de l'app où le glitch reste marqué : c'est le logo.
    private var logo: some View {
        ZStack {
            Text("GLITCH")
                .foregroundStyle(.bug.opacity(0.85))
                .offset(x: -3, y: 1)
            Text("GLITCH")
                .foregroundStyle(.menthe.opacity(0.85))
                .offset(x: 3, y: -1)
            Text("GLITCH")
                .foregroundStyle(.white)
        }
        .font(.system(size: 64, weight: .black))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Glitch")
        .accessibilityAddTraits(.isHeader)
    }
}

// L'illustration : la maison à gauche, un chemin en pointillés qui grimpe
// jusqu'au drapeau, et deux petites barres « glitch » sur le chemin.
// Dessinée en code (pas d'image) : nette sur tous les écrans.
private struct CheminAventure: View {
    var body: some View {
        Canvas { contexte, taille in
            let l = taille.width
            let h = taille.height

            // Le sol
            var sol = Path()
            sol.move(to: CGPoint(x: 0, y: h * 0.92))
            sol.addLine(to: CGPoint(x: l, y: h * 0.92))
            contexte.stroke(sol, with: .color(.white.opacity(0.2)), lineWidth: 1.5)

            // La maison (contour)
            let gauche = l * 0.05, droite = l * 0.17
            let base = h * 0.92, murs = h * 0.74, toit = h * 0.6
            var maison = Path()
            maison.move(to: CGPoint(x: gauche, y: base))
            maison.addLine(to: CGPoint(x: gauche, y: murs))
            maison.addLine(to: CGPoint(x: (gauche + droite) / 2, y: toit))
            maison.addLine(to: CGPoint(x: droite, y: murs))
            maison.addLine(to: CGPoint(x: droite, y: base))
            contexte.stroke(maison, with: .color(.white),
                            style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))

            // Le chemin en pointillés, de la maison au drapeau
            var chemin = Path()
            chemin.move(to: CGPoint(x: l * 0.2, y: h * 0.86))
            chemin.addCurve(to: CGPoint(x: l * 0.48, y: h * 0.55),
                            control1: CGPoint(x: l * 0.32, y: h * 0.8),
                            control2: CGPoint(x: l * 0.38, y: h * 0.56))
            chemin.addCurve(to: CGPoint(x: l * 0.68, y: h * 0.42),
                            control1: CGPoint(x: l * 0.6, y: h * 0.54),
                            control2: CGPoint(x: l * 0.7, y: h * 0.56))
            chemin.addCurve(to: CGPoint(x: l * 0.85, y: h * 0.2),
                            control1: CGPoint(x: l * 0.64, y: h * 0.18),
                            control2: CGPoint(x: l * 0.76, y: h * 0.2))
            contexte.stroke(chemin, with: .color(.white),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.1, 10]))

            // Les deux barres glitch posées sur le chemin
            contexte.fill(Path(CGRect(x: l * 0.38, y: h * 0.53, width: l * 0.22, height: 6)),
                          with: .color(.menthe))
            contexte.fill(Path(CGRect(x: l * 0.5, y: h * 0.42, width: l * 0.09, height: 6)),
                          with: .color(.bug))

            // Le drapeau d'arrivée : le mât, puis le fanion menthe
            var mat = Path()
            mat.move(to: CGPoint(x: l * 0.86, y: h * 0.2))
            mat.addLine(to: CGPoint(x: l * 0.86, y: h * 0.02))
            contexte.stroke(mat, with: .color(.white), lineWidth: 2.5)

            var fanion = Path()
            fanion.move(to: CGPoint(x: l * 0.86, y: h * 0.02))
            fanion.addLine(to: CGPoint(x: l * 0.94, y: h * 0.07))
            fanion.addLine(to: CGPoint(x: l * 0.86, y: h * 0.12))
            fanion.closeSubpath()
            contexte.fill(fanion, with: .color(.menthe))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    BienvenueView()
}
