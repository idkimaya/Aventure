//
//  Lune.swift
//  Aventure
//
//  La lune avec un halo doux, au centre de l'écran de repos.
//

import SwiftUI

struct Lune: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(.menthe.opacity(0.05))
                .frame(width: 200, height: 200)
            Circle()
                .fill(.menthe.opacity(0.08))
                .frame(width: 140, height: 140)
            Image(systemName: "moon.fill")
                .font(.system(size: 64))
                .foregroundStyle(.menthe)
        }
    }
}

#Preview {
    Lune()
        .padding()
        .background(.fondGlitch)
}
