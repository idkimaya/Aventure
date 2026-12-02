////
////  StatCarteView.swift
////  Aventure
////
////  Created by apprenant84 on 02/12/2026.
////
//
//  StatCarteView.swift

import SwiftUI


struct StatAventurier: Identifiable {
    let valeur: String
    let libelle: String
    var id: String { libelle }
}


struct StatCarteView: View {
    let stat: StatAventurier

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(stat.valeur)
                .font(.title3)
                .bold()
                .foregroundStyle(Color.menthe)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(stat.libelle)
                .font(.caption)
                .foregroundStyle(.gray)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1)))
    }
}

#Preview {
    StatCarteView(stat: StatAventurier(valeur: "12", libelle: "aventures"))
        .padding()
        .background(Color.fondGlitch)
}
