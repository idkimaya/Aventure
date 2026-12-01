//
//  CarnetView.swift
//  Aventure
//
//  Created by Apprenant 109 on 01/12/2026.
//

import SwiftUI
import MapKit

struct CarnetView: View {
    var body: some View {
        Map {
            ForEach(exemplesSouvenirs) { souvenir in
                Marker(souvenir.titre, coordinate: souvenir.coordonnee)
            }
        }
    }
}

#Preview {
    CarnetView()
}
