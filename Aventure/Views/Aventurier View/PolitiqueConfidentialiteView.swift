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
                }
                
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
