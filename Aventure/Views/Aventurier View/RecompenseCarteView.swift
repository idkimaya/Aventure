//
//  RecompenseCarteView.swift
//  Aventure
//
//  Created by Apprenant 109 on 07/12/2026.
//

import SwiftUI

struct RecompenseCarteView: View {
    let niveau: Int
    let titre: String
    let sousTitre: String
    let debloque: Bool
    // false = pas encore d'image à télécharger : on cache la flèche
    var telechargeable = true

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: debloque ? "shield" : "lock")
                .font(.title3)
                .foregroundStyle(debloque ? Color.menthe : .gray)
                .frame(width: 52, height: 52)
            VStack(alignment: .leading) {
                Text("niveau \(niveau)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(debloque ? Color.menthe : .gray)
                Text(titre)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(sousTitre)
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
            Spacer()
            if debloque && telechargeable {
                Image(systemName: "arrow.down.circle")
                    .font(.title2)
                    .foregroundStyle(Color.menthe)
            }
        }
        .padding()
        .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(debloque ? Color.menthe : .clear)
        )
    }
}

#Preview {
    VStack {
        RecompenseCarteView(niveau: 1, titre: "Guerrier débutant", sousTitre: "Touche pour télécharger l'image", debloque: true)
        RecompenseCarteView(niveau: 2, titre: "Guerrier confirmé", sousTitre: "Débloqué dans 2 quêtes", debloque: false)
    }
    .padding()
    .background(Color.fondGlitch)
}
