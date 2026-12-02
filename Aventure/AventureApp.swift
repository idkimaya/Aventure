//
//  AventureApp.swift
//  Aventure
//
//  Created by apprenant84 on 27/11/2026.
//

import SwiftUI
import SwiftData

@main
struct AventureApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        } .modelContainer(for: [Quete.self, Aventurier.self])
    }
}
