//
//  PreferenceView.swift
//  Aventure
//
//  Created by apprenant84 on 03/12/2026.
//

import SwiftUI
import SwiftData

struct PreferenceView: View {
    @AppStorage("dureeQuete") private var dureeQuete = 10
  
    
    private let choixDurees = [5, 10, 20]
    
    var body: some View {
        ZStack{
            Color.fondGlitch
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20) {
                //                Text("Mes préféreneces")
                //                    .font(.largeTitle)
                //                    .bold()
                //                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mes préféreneces")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.white)
                    Text("Des quêtes à ton rythme.")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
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
                
                
                Spacer()
                
            }.padding()
            
            //si aucun profil n'existe encore prend l'exemple
//                .onAppear {
//                    if profils.isEmpty {
//                        context.insert(Aventurier.exemple())
//                    }
//                }
        }
    } 

}

#Preview {
    PreferenceView()
}
