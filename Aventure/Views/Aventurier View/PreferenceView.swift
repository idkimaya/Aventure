//
//  PreferenceView.swift
//  Aventure
//
//  Created by apprenant84 on 03/12/2026.
//

import SwiftUI

struct PreferenceView: View {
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
                
                Text("Ce qui me plaît")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .bold()
                Text("Durée d'une quête")
                    .font(.headline)
                    .foregroundStyle(.white)
                
            }
            Spacer()
            
        }
    }
}

#Preview {
    PreferenceView()
}
