//
//  ReglageIconView.swift
//  Aventure
//
//  Created by apprenant84 on 02/12/2026.
//

import SwiftUI

struct ReglageIconView: View {
    let icone: String
    let titre: String
 
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icone)
                .foregroundStyle(Color.menthe)
                .frame(width: 36, height: 36)
                .background(Color.fondGlitch.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))

            Text(titre)
                .foregroundStyle(.white)
//                .foregroundStyle(.black)

            Spacer()

          
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundStyle(.gray)
        }
        .padding(14)
        .contentShape(Rectangle())
    }
}

#Preview {
    ReglageIconView(icone: "heart", titre: "test")
}
