//
//  ReglageLigneView.swift
//  Aventure
//
//  Created by apprenant84 on 07/12/2026.
//

import SwiftUI

struct ReglageLigneView: View {
    let icon: String
    let tittle: String
    var sousTitre: String? = nil
    var valeur: String? = nil
    var estActive: Binding<Bool>? = nil

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundStyle(Color.menthe)
                .frame(width: 36, height: 36)
                .background(Color.fondGlitch.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
                .symbolEffect(.bounce, value: estActive?.wrappedValue)
            //animation pour la vibration

            VStack(alignment: .leading, spacing: 2) {
                Text(tittle)
                    .foregroundStyle(.white)

                if let sousTitre {
                    Text(sousTitre)
                        .font(.caption2)
                        .foregroundStyle(.gray)
                }
            }

            Spacer()

            if let estActive {
                Toggle("", isOn: estActive)
                    .labelsHidden()
                    .tint(Color.menthe)
            } else {
                if let valeur {
                    Text(valeur)
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(.gray)
            }
        }
        .padding(14)
        .contentShape(Rectangle())
    }
}

#Preview {
    ReglageLigneView(icon: "heart", tittle: "test")
}
