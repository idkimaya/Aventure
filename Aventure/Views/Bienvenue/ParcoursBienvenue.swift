//
//  ParcoursBienvenue.swift
//  Aventure
//
//  Les écrans de bienvenue, dans l'ordre : BienvenueView (« Commencer »)
//  puis PrincipeView (« Continuer »). Affichés une seule fois, par RootView.
//

import SwiftUI

struct ParcoursBienvenue: View {
    // Appelé à la fin du parcours (RootView retient que c'est vu)
    var terminer: () -> Void = {}

    // 0 = Bienvenue, 1 = Le principe
    @State private var page = 0

    var body: some View {
        ZStack {
            if page == 0 {
                BienvenueView {
                    withAnimation(.easeInOut(duration: 0.35)) { page = 1 }
                }
                .transition(.asymmetric(insertion: .opacity,
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            } else {
                PrincipeView(continuer: terminer)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        // Le fond reste sombre pendant le glissement d'une page à l'autre
        .background(Color.fondGlitch.ignoresSafeArea())
    }
}

#Preview {
    ParcoursBienvenue()
}
