//
//  BienvenueView.swift
//  Aventure
//
//  Created by Tiina on 02/12/2026.
//

import SwiftUI

struct BienvenueView: View {
    var body: some View {
        
        ZStack {
            Color("fondGlitch")
                .ignoresSafeArea()
            BandesGlitch()

            VStack(alignment: .leading, spacing: 0) {
                
                ZStack {
                    Text("GLITCH")
                        .foregroundStyle(Color("bug").opacity(0.85))
                        .offset(x: -3)
                    Text("GLITCH")
                        .foregroundStyle(Color("menthe").opacity(0.85))
                        .offset(x: 3)
                    Text("GLITCH")
                        .foregroundStyle(.white)
                }
                .font(.system(size: 56, weight: .black).width(.expanded))
                .kerning(1)
                    .padding(.top, 24)

                Text("[ l’aventure au quotidien ]")
                    .font(.footnote.monospaced())
                    .foregroundStyle(Color("menthe"))
                    .padding(.top, 10)

                Spacer(minLength: 24)

                Text("Plante ta routine.")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("80 % de repères, 20 % de détour.")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 6)

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 520)
        }
    }
}

#Preview {
    BienvenueView()
}
