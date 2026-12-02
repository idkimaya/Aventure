//
//  AventurierView.swift
//  Aventure
//
//  Created by apprenant84 on 02/12/2026.
//

import SwiftUI
import SwiftData


struct AventurierView: View {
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

                    
                    Text("[ réglages ]")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(Color.menthe)

                    VStack(spacing: 0) {
                        NavigationLink {
                            Text("Mes préférences")   
                        } label: {
                            LigneReglage(icone: "heart", titre: "Mes préférences")
                        }

                        Divider().overlay(Color.white.opacity(0.1))

                        NavigationLink {
                            Text("Ma zone de jeu")
                        } label: {
                            LigneReglage(icone: "mappin.and.ellipse", titre: "Ma zone de jeu", valeur: "2 km")
                        }

                        Divider().overlay(Color.white.opacity(0.1))

                        NavigationLink {
                            Text("Réglages et confidentialité")
                        } label: {
                            LigneReglage(icone: "shield", titre: "Réglages et confidentialité")
                        }
                    }
                    .buttonStyle(.plain)
                    .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))

                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
        }
    }
}


struct LigneReglage: View {
    let icone: String
    let titre: String
    var valeur: String? = nil    // optionnelle le "2 km" n'existe que sur une ligne

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icone)
                .foregroundStyle(Color.menthe)
                .frame(width: 36, height: 36)
                .background(Color.fondGlitch.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))

            Text(titre)
                .foregroundStyle(.white)

            Spacer()

            if let valeur {
                Text(valeur)
                    .foregroundStyle(.gray)
            }

            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundStyle(.gray)
        }
        .padding(14)
        .contentShape(Rectangle())
    }
}

#Preview {
    AventurierView()
}
