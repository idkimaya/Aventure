//
//  AventurierView.swift
//  Aventure
//
//  Created by apprenant84 on 02/12/2026.
//

import SwiftUI

struct AventurierView: View {
    var body: some View {
        ZStack{
            Color.fondGlitch
                .ignoresSafeArea()
            
            VStack(alignment: .leading){
                Text("Aventurier")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                HStack{
                    ZStack{
                        Circle()
                            .frame(width: 72)
                            .foregroundStyle(.carteGlitch)
                            .overlay(
                                Circle()
                                    .stroke(Color.menthe, lineWidth: 2))
                        Image(systemName: "person")
                            .resizable()
                            .foregroundStyle(.menthe)
                            .frame(width: 24, height: 25)
                    }
                    VStack(alignment: .leading){
                        Text("Ton aventure")
                            .font(.headline)
                            .bold()
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                        Text("En exploration depuis le 2 octobre")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                            .padding(.horizontal)
                    }
                    
                    
                }
                
                
            }
        }
    }
}

#Preview {
    AventurierView()
}
