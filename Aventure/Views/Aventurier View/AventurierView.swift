//
//  AventurierView.swift
//  Aventure
//
//  Created by apprenant84 on 02/12/2026.
//

import SwiftUI
import SwiftData


struct AventurierView: View {
    // La tab bar : l'onglet courant et l'identité d'animation partagée
    @Binding var onglet: Onglet
    var espaceSelection: Namespace.ID

    @AppStorage("dureeQuete") private var dureeQuete = 10 // stock comme pour un favoris
    private let choixDurees = [5, 10, 20]
    
    @Query private var profils: [Aventurier]

        private var aventurier: Aventurier? { profils.first }

        private var stats: [StatAventurier] {
            [
                StatAventurier(valeur: "\(aventurier?.aventures ?? 0)", libelle: "aventures"),
                StatAventurier(valeur: "5", libelle: "quartiers"),
                StatAventurier(valeur: "14,6 km", libelle: "parcours")   // tt ca en dur
            ]
        }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.fondGlitch
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {
                    Text("Aventurier")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.white)

                    
                    HStack(spacing: 16) {
                        Circle()
                            .fill(Color.carteGlitch)
                            .frame(width: 72, height: 72)
                            .overlay(Circle().stroke(Color.menthe, lineWidth: 2))
                            .overlay(
                                Image(systemName: "person")
                                    .font(.title)
                                    .foregroundStyle(Color.menthe)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ton aventure")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("En exploration depuis le 2 octobre")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                        }
                    }

                    
                    HStack(spacing: 12) {
                        ForEach(stats) { stat in
                            StatCarteView(stat: stat)
                        }
                    }
                    
                    Text("Durée d'une quête")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Picker("Durée", selection: $dureeQuete) {
                        ForEach(choixDurees, id: \.self) { minutes in
                            Text("\(minutes) min").tag(minutes)
                        }
                    }
                    .pickerStyle(.segmented)

                    
                    Text("[ réglages ]")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(Color.menthe)

                    VStack(spacing: 0) {
//                        NavigationLink {
//                            PreferenceView()
//                        } label: {
//                            ReglageIconView(icone: "heart", titre: "Mes préférences")
//                        }

                        Divider().overlay(Color.white.opacity(0.1))

                        NavigationLink {
                            Text("Classement et récompences")
                        } label: {
                            
                            ReglageIconView(icone: "trophy", titre: "Classement et récompences")
                        }

                        Divider().overlay(Color.white.opacity(0.1))

                        NavigationLink {
                            ReglageView()
                        } label: {
                            ReglageIconView(icone: "shield", titre: "Réglages et confidentialité")
                        }
                    }
                    .buttonStyle(.plain)
                    .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))

                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            // Barre posée sur cette page seulement : dans le NavigationStack,
            // donc absente des écrans poussés par-dessus.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                TabBarView(ongletChoisi: $onglet, espaceSelection: espaceSelection)
            }
        }
    }
}


#Preview {
    @Previewable @State var onglet: Onglet = .aventurier
    @Previewable @Namespace var espace

    AventurierView(onglet: $onglet, espaceSelection: espace)
}
