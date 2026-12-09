//
//  BienvenueView.swift
//  Aventure
//
//  Created by Tiina on 02/12/2026.
//
//  La première page de l'app : le nom, le principe en une phrase,
//  l'illustration du chemin, puis « Commencer » qui ouvre PresentationView.
//

import SwiftUI
import SwiftData

struct BienvenueView: View {
    // Appelé quand l'introduction est finie (bouton « Découvrir les quêtes »
    // de PresentationView).
    // Par défaut, rien : l'app se charge du branchement (voir AventureApp).
    var actionTerminer: () -> Void = {}

    var body: some View {
        
        ZStack {
            Color("fondGlitch")
                .ignoresSafeArea()
            BandesGlitch()

            VStack(alignment: .leading, spacing: 0) {
                
                ZStack {
                    Color("fondGlitch")
                    // Les bandes du haut sont masquées : le titre « GLITCH » est
                    // très grand et elles le barreraient (voir BandesIntro)
                    BandesIntro(bandesDuHaut: false)
                }
                .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 0) {
                    enTete
                        .padding(.top, 24)

                    Spacer(minLength: 24)

                    // Le chemin : la maison, le trajet pointillé, le drapeau
                    CheminGlitch()
                        .frame(height: 120)

                    Rectangle()
                        .fill(.white.opacity(0.12))
                        .frame(height: 1)
                        .padding(.top, 18)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Plante ta routine.")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)

                        Text("Chaque jour, une petite aventure à quelques minutes de chez toi. 80 % de repères, 20 % de détour.")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.6))
                            // Le texte peut passer sur plusieurs lignes sans être coupé
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 24)

                    Spacer(minLength: 32)

                    NavigationLink {
                        PresentationView(actionTerminer: actionTerminer)
                    } label: {
                        Text("Commencer")
                            .font(.headline)
                            .foregroundStyle(Color("fondGlitch"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("menthe"), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Text("Pas besoin de compte pour essayer.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                        .padding(.bottom, 8)
                }
                .padding(.horizontal, 24)
                // 520 : sur iPad, le contenu reste une colonne lisible
                .frame(maxWidth: 520, maxHeight: .infinity, alignment: .top)
            }
            // Pas de barre en haut sur cette page : le titre suffit
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Color("menthe"))
        .preferredColorScheme(.dark)
    }

    // MARK: - Les morceaux de la page

    // « GLITCH » avec ses deux copies de couleur, puis la signature
    private var enTete: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Dessiné ici plutôt qu'avec TitreGlitch : ce logotype a besoin
            // d'un corps plus grand (.width(.expanded)) et d'un kerning que
            // TitreGlitch ne permet pas de régler autrement qu'en le modifiant.
            ZStack {
                Text("GLITCH")
                    .foregroundStyle(Color("bug").opacity(0.85))
                    .offset(x: -3)
                Text("GLITCH")
                    .foregroundStyle(Color("menthe").opacity(0.85))
                    .offset(x: 3)
                Text("GLITCH")
                    .foregroundStyle(.white)
            }
            .font(.system(size: 56, weight: .black).width(.expanded))
            .kerning(1)
            // VoiceOver ne lit le nom qu'une fois (et pas les 3 copies)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Glitch")

            Text("[ l’aventure au quotidien ]")
                .font(.footnote.monospaced())
                .foregroundStyle(Color("menthe"))
                .padding(.top, 10)
        }
    }
}

// MARK: - L'illustration

// Une maison à gauche, un trajet pointillé qui monte vers un drapeau à droite,
// et deux petites barres posées sur le trajet. Purement décoratif.
private struct CheminGlitch: View {
    var body: some View {
        GeometryReader { geo in
            let largeur = geo.size.width
            let hauteur = geo.size.height

            ZStack(alignment: .topLeading) {
                CheminPointille()
                    .stroke(.white.opacity(0.5),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 7]))

                // Les deux barres, comme des étapes sur le trajet
                Capsule()
                    .fill(Color("menthe"))
                    .frame(width: 26, height: 4)
                    .position(x: largeur * 0.36, y: hauteur * 0.70)

                Capsule()
                    .fill(Color("bug"))
                    .frame(width: 26, height: 4)
                    .position(x: largeur * 0.62, y: hauteur * 0.44)

                Image(systemName: "house")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
                    .position(x: largeur * 0.10, y: hauteur * 0.66)

                Image(systemName: "flag.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Color("menthe"))
                    .position(x: largeur * 0.88, y: hauteur * 0.22)
            }
        }
        .accessibilityHidden(true)
    }
}

// La courbe du trajet, tracée en pointillés (voir le stroke dans CheminGlitch)
private struct CheminPointille: Shape {
    func path(in rect: CGRect) -> Path {
        var chemin = Path()
        chemin.move(to: CGPoint(x: rect.width * 0.17, y: rect.height * 0.66))
        chemin.addCurve(to: CGPoint(x: rect.width * 0.86, y: rect.height * 0.30),
                        control1: CGPoint(x: rect.width * 0.42, y: rect.height * 1.00),
                        control2: CGPoint(x: rect.width * 0.60, y: rect.height * 0.02))
        return chemin
    }
}

// Un seul aperçu, et il est branché : « Commencer » ouvre la présentation,
// « Découvrir les quêtes » amène à Quête du jour. Le parcours complet est
// décrit une seule fois, dans ApercuIntroduction (voir PresentationView.swift).
#Preview("Introduction complète") {
    ApercuIntroduction()
        .preferredColorScheme(.dark)
        .modelContainer(for: [Quete.self, Aventurier.self, Souvenir.self],
                        inMemory: true)
}
