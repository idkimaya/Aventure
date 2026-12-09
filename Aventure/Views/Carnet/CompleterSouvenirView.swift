//
//  CompleterSouvenirView.swift
//  Aventure
//
//  L'écran d'un souvenir, avec deux modes :
//  - lecture : on lit le texte, avec un bouton « Modifier » ;
//  - modification : on écrit dans une COPIE du texte (le brouillon),
//    et on peut choisir une autre photo dans la galerie (copie aussi).
//    « Enregistrer » garde les changements, « Annuler » les oublie :
//    si on efface ou modifie par erreur, le vrai souvenir n'a pas bougé.
//

import SwiftUI
import SwiftData
import PhotosUI

struct CompleterSouvenirView: View {
    // Le souvenir enregistré dans SwiftData
    let souvenir: Souvenir

    // true = on arrive directement en mode modification (depuis « Compléter un souvenir »)
    var modifierDesLeDebut = false

    // La base SwiftData, pour enregistrer tout de suite quand on touche « Enregistrer »
    @Environment(\.modelContext) private var contexte

    // true = on est en train d'écrire
    @State private var enModification = false

    // La copie du texte pendant qu'on écrit
    @State private var brouillon = ""

    // La photo sélectionnée dans la galerie, puis la photo elle-même (nil = pas de nouvelle photo)
    @State private var selectionGalerie: PhotosPickerItem?
    @State private var brouillonPhoto: Data?

    // Pour revenir à la liste après la suppression
    @Environment(\.dismiss) private var retour

    // true = l'alerte « Supprimer ce souvenir ? » est affichée
    @State private var confirmerSuppression = false

    // true = le souvenir vient d'être supprimé : on n'affiche plus rien de lui
    // (lire un souvenir supprimé de SwiftData peut faire planter l'app)
    @State private var estSupprime = false

    var body: some View {
        if estSupprime {
            Color.fondGlitch.ignoresSafeArea()
        } else {
            contenu
        }
    }

    private var contenu: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // La photo dans un cadre de taille FIXE (225 × 300, format portrait 3:4
                // comme les photos des souvenirs) : toutes les photos ont la même taille.
                // Une photo d'un autre format (ex. paysage) remplit le cadre et est un peu rognée.
                // Sans photo : le même cadre, avec l'icône commune (comme dans le carnet).
                Color.carteGlitch
                    .frame(width: 225, height: 300)
                    .overlay {
                        if let photoAMontrer {
                            photoAMontrer
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: Souvenir.iconeSansPhoto)
                                .font(.system(size: 64))
                                .foregroundStyle(.menthe.opacity(0.6))
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .frame(maxWidth: .infinity)

                // Bouton pour choisir une autre photo (seulement en modification)
                if enModification {
                    PhotosPicker(selection: $selectionGalerie, matching: .images) {
                        Label(souvenir.aUnePhoto ? "Changer la photo" : "Ajouter une photo",
                              systemImage: "photo")
                            .font(.subheadline.bold())
                            .foregroundStyle(.menthe)
                    }
                    .frame(maxWidth: .infinity)
                }

                TitreGlitch(texte: souvenir.titre, surUneLigne: false)

                Text("\(souvenir.ville) · \(souvenir.dateTexte)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.menthe)

                if enModification {
                    // Mode modification : on écrit dans le brouillon
                    TextEditor(text: $brouillon)
                        .foregroundStyle(.white)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 220)
                        .padding(12)
                        .background(.carteGlitch, in: RoundedRectangle(cornerRadius: 16))
                } else if souvenir.texte.isEmpty {
                    // Mode lecture, mais rien d'écrit pour l'instant
                    Text("Pas encore de texte. Touche « Modifier » pour écrire.")
                        .foregroundStyle(.white.opacity(0.5))
                } else {
                    // Mode lecture : le texte enregistré
                    Text(souvenir.texte)
                        .foregroundStyle(.white)
                }

                // Supprimer le souvenir (seulement en lecture, pour ne pas le toucher par erreur en écrivant)
                if !enModification {
                    Button(role: .destructive) {
                        confirmerSuppression = true
                    } label: {
                        Label("Supprimer ce souvenir", systemImage: "trash")
                            .font(.subheadline.bold())
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .overlay { Capsule().stroke(.red.opacity(0.6)) }
                    }
                    .padding(.top, 24)
                }
            }
            // Toute la largeur de l'écran, même quand le texte est court
            // (sinon la page devient une colonne étroite avec du noir sur les côtés)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .fondAvecGlitch()
        // Pendant la modification, pas de flèche retour : on choisit Annuler ou Enregistrer
        .navigationBarBackButtonHidden(enModification)
        .toolbar {
            if enModification {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        // On oublie les brouillons : le souvenir reste comme avant
                        brouillonPhoto = nil
                        selectionGalerie = nil
                        enModification = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        // On garde les brouillons dans le souvenir…
                        souvenir.texte = brouillon
                        if let brouillonPhoto {
                            souvenir.photoChoisie = brouillonPhoto
                        }
                        // …et on enregistre tout de suite (sans attendre l'enregistrement
                        // automatique, qui peut être perdu si l'app est fermée juste après)
                        try? contexte.save()
                        brouillonPhoto = nil
                        selectionGalerie = nil
                        enModification = false
                    }
                }
            } else {
                ToolbarItem(placement: .primaryAction) {
                    Button("Modifier") {
                        commencerModification()
                    }
                }
            }
        }
        .onAppear {
            if modifierDesLeDebut {
                commencerModification()
            }
        }
        .alert("Supprimer ce souvenir ?", isPresented: $confirmerSuppression) {
            Button("Annuler", role: .cancel) {}
            Button("Supprimer", role: .destructive) { supprimerLeSouvenir() }
        } message: {
            Text("Le texte et la photo seront effacés. C'est définitif.")
        }
        // Quand on choisit une photo dans la galerie, on la charge dans le brouillon
        .onChange(of: selectionGalerie) { _, choix in
            Task {
                brouillonPhoto = try? await choix?.loadTransferable(type: Data.self)
            }
        }
    }

    // La photo à montrer : la nouvelle (brouillon) si on en a choisi une,
    // sinon celle du souvenir, ou rien s'il n'a pas de photo
    var photoAMontrer: Image? {
        if let brouillonPhoto, let nouvelleImage = UIImage(data: brouillonPhoto) {
            return Image(uiImage: nouvelleImage)
        }
        if souvenir.aUnePhoto {
            return souvenir.image
        }
        return nil
    }

    // Efface le souvenir de SwiftData, puis revient à la liste
    func supprimerLeSouvenir() {
        estSupprime = true          // d'abord : la page ne lit plus le souvenir
        contexte.delete(souvenir)
        try? contexte.save()
        retour()
    }

    // Copie le texte du souvenir dans le brouillon, puis passe en mode modification
    func commencerModification() {
        brouillon = souvenir.texte
        enModification = true
    }
}

#Preview {
    NavigationStack {
        CompleterSouvenirView(souvenir: Souvenir.exemples()[0])
    }
    .modelContainer(Souvenir.apercu)
    .environment(\.colorScheme, .dark)
}
