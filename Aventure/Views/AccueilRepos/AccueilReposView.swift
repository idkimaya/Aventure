//
//  AccueilReposView.swift
//  Aventure
//
//  Écran « Accueil en repos », affiché après la 3e quête du jour.
//  But : faire comprendre que le cerveau a besoin d'une pause,
//  et proposer deux choix : revoir ses souvenirs ou compléter un souvenir.
//  La lune vient du court-métrage (plan 31 : « l'app affiche la lune », centrée).
//  La tab bar n'est pas incluse (gérée par une autre personne de l'équipe).
//

import SwiftUI
import SwiftData

struct AccueilReposView: View {
    // Les photos des 3 souvenirs du jour (écrites en dur pour l'instant)
    let photosDuJour = ["photoBoulangerie", "photoBanc", "photoChat"]

    // true = l'écran « Carnet de souvenirs » est affiché
    @State private var montrerSouvenirs = false

    // true = la liste « Compléter un souvenir » est affichée
    @State private var montrerCompleter = false

    // Musique d'ambiance : le choix (activée ou non) est gardé même si on ferme l'app
    @AppStorage("musiqueReposActive") private var musiqueActive = true
    @State private var musique = LecteurMusique(fichier: "MusiqueRepos")

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // La lune (illustration), puis le message, tout aligné à gauche
            VStack(alignment: .leading, spacing: 24) {
                Lune()
                    .frame(maxWidth: .infinity)

                // Niveau 1 + 2 : le message, puis pourquoi (règle du 80 / 20, diapo « notre contexte »)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ton cerveau a besoin\nd’une pause.")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)

                    Text("Ton cerveau aime 20 % de nouveauté et 80 % de repères. Ta part de nouveauté est faite : laisse le sommeil garder tes souvenirs.")
                        .foregroundStyle(.white.opacity(0.6))
                }

                // Niveau 3 : les infos pratiques, regroupées sur une ligne, même style
                HStack(spacing: 8) {
                    // Écrit en dur : à relier au nombre de quêtes faites aujourd'hui
                    Pastille2(texte: "2 / 2 Aventures")

                    // ⚠️ Écrit en dur pour la maquette : à remplacer par un COMPTE À REBOURS
                    // (ex. « Retour dans 14 h 20 »), calculé à partir d'autres variables :
                    //  - l'heure actuelle (Date.now), qui avance toute seule ;
                    //  - l'heure de déblocage des quêtes (le lendemain à 9 h) ;
                    //  - le nombre de quêtes faites aujourd'hui (l'écran de repos s'affiche après la 3e).
                    // Temps restant = heure de déblocage - heure actuelle.
                    // En SwiftUI : Text(timerInterval: .now...deblocage) ou une TimelineView.
                    Pastille2(texte: "Retour demain 9 h")
                }
            }

            Spacer()

            // Les deux choix, en bas (près du pouce)
            VStack(spacing: 0) {
                // Ouvre les souvenirs en cartes (RevoirSouvenirsView)
                Button {
                    montrerSouvenirs = true
                } label: {
                    LigneChoix(titre: "Carnet de souvenirs", photos: photosDuJour)
                }

                Divider()
                    .overlay(.white.opacity(0.1))
                    .padding(.leading, 16)

                // Ouvre la liste des souvenirs à compléter (ChoisirSouvenirView)
                Button {
                    montrerCompleter = true
                } label: {
                    LigneChoix(titre: "Compléter un souvenir", icone: "square.and.pencil")
                }
            }
            .buttonStyle(.plain)
            .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.1)))
            // Place laissée en bas pour la tab bar (environ sa hauteur).
            // Si la tab bar est une TabView classique, iOS laisse déjà cette place :
            // dans ce cas, remettre 24.
            .padding(.bottom, 100)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        // Bouton pour couper / remettre la musique, en haut à droite
        .overlay(alignment: .topTrailing) {
            Button {
                musiqueActive.toggle()
            } label: {
                Image(systemName: musiqueActive ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.1), in: Circle())
            }
            .accessibilityLabel(musiqueActive ? "Couper la musique" : "Activer la musique")
            .padding(.trailing, 24)
            .padding(.top, 8)
        }
        .background(.fondGlitch)
        // La musique joue quand l'écran est affiché, et s'arrête quand on le quitte
        .onAppear {
            if musiqueActive { musique.jouer() }
        }
        .onDisappear {
            musique.arreter()
        }
        .onChange(of: musiqueActive) { _, active in
            if active { musique.jouer() } else { musique.arreter() }
        }
        // Les souvenirs s'ouvrent par-dessus ; on ferme avec la croix ou en glissant vers le bas
        .sheet(isPresented: $montrerSouvenirs) {
            RevoirSouvenirsView()
                .presentationDragIndicator(.visible)
        }
        // La liste des souvenirs à compléter, par-dessus aussi
        .sheet(isPresented: $montrerCompleter) {
            ChoisirSouvenirView()
        }
    }
}

#Preview {
    AccueilReposView()
        .modelContainer(Souvenir.apercu)
}
