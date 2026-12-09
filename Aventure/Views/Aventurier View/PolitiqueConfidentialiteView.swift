//
//  PolitiqueConfidentialiteView.swift
//  Aventure
//
//  Created by apprenant84 on 08/12/2026.
//

import SwiftUI

struct PolitiqueConfidentialiteView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack{
            ZStack{
                Color.fondGlitch
                    .ignoresSafeArea()
                
                ScrollView{
                    
                    VStack(alignment: .leading, spacing: 20){
                        Text("Politique de confidentialité")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.white)
                        
                        Text("[ protection des données ]")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(Color.menthe)
                        
                        
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Stockage 100 % local", systemImage: "iphone")
                            .font(.headline)
                            .foregroundStyle(.white)
                        
                        Text("Tes préférences, ton profil d'aventurier et tes souvenirs restent enregistrés uniquement sur ton iPhone. Aucune donnée n'est envoyée sur un serveur externe ni revendue.")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Accès à tes photos", systemImage: "photo")
                            .font(.headline)
                            .foregroundStyle(.white)
                        
                        Text("L'accès à ta photothèque sert uniquement à illustrer ton journal d'aventures. Tu peux modifier cette autorisation à tout moment dans les réglages de ton iPhone.")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Suppression de ton compte", systemImage: "trash")
                            .font(.headline)
                            .foregroundStyle(.white)
                        
                        Text("Tu peux effacer l'ensemble de ton profil et de tes données locales à tout moment depuis l'écran Réglages.")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
                }.padding()
                
            }
        }.toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Fermer") {
                    dismiss()
                }
                .font(.headline)
                .foregroundStyle(Color.menthe)
            }
        }.preferredColorScheme(.dark)
        
    }
}

#Preview {
    PolitiqueConfidentialiteView()
}
