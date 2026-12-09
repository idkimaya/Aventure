//
//  ReglageView.swift
//  Aventure
//
//  Created by apprenant84 on 07/12/2026.
//

import SwiftUI
import AudioToolbox
import SwiftData

struct ReglageView: View {
    @AppStorage("vibrations") private var vibrations = true
    //stock la var dans le tel pour permettre la vibration avec AudioToolbox
    
    @State private var vm = ReglageViewModel()
    @Environment(\.scenePhase) private var scenePhase
    //pour les acces au reglages du tel
    
    @State private var afficherPolitique = false //pour le sheet
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var retour
    @State private var afficherAlerteSuppression = false
    //pour supp le compte
    
    var body: some View {
        ZStack{
            VStack(alignment: .leading, spacing: 24){
                TitreGlitch(texte: "Réglages")
                Text("[ notifications ]")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(Color.menthe)
                VStack{
                    
                    VStack{
                        ReglageLigneView(
                            icon: "iphone.radiowaves.left.and.right",
                            tittle: "Vibrations",
                            estActive: $vibrations
                        )
                        .onChange(of: vibrations) { _, estActive in
                            if estActive {
                                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                            }
                        }
                    }.background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
                    
                    
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("[ données ]")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.menthe)
                        
                        VStack(spacing: 0) {
                            //                            Button {
                            //
                            //                            } label: {
                            //                                ReglageLigneView(
                            //                                    icon: "bell",
                            //                                    tittle: "Notifications",
                            //                                    valeur: vm.statutNotifications
                            //                                )
                            //                            }
                            
                            Divider().background(Color.white.opacity(0.1)).padding(.horizontal, 14)
                            
                            Button {
                                vm.ouvrirReglagesiPhone()
                            } label: {
                                ReglageLigneView(icon: "photo", tittle: "Photos", valeur: vm.statutPhotos)
                            }
                            Divider().background(Color.white.opacity(0.1)).padding(.horizontal, 14)
                            
                            Button {
                                afficherPolitique = true
                            } label: {
                                ReglageLigneView(icon: "doc.text", tittle: "Politique de confidentialité")
                            }
                            
                            
                            
                        }
                        .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
                    }
                    Button {
                        afficherAlerteSuppression = true
                    } label: {
                        Text("Supprimer mon compte")
                            .font(.headline)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .overlay { Capsule().stroke(.red.opacity(0.8)) }
                    }.alert("Veux-tu vraiment supprimer ton compte ?", isPresented: $afficherAlerteSuppression) {
                        Button("Annuler", role: .cancel) {}
                        Button("Confirmer", role: .destructive) {
                            supprimerLeCompte()
                        }
                    } message: {
                        Text("Tes quêtes, ton niveau et tes souvenirs seront effacés. C'est définitif.")
                    }.padding()
                    
                    Spacer()
                    
                    
                }
            }.padding()
                .onAppear {
                    vm.verifierPhotos()
                }
                .onChange(of: scenePhase) { _, nouvellePhase in
                    if nouvellePhase == .active {
                        vm.verifierPhotos()
                    }
                }
                .sheet(isPresented: $afficherPolitique) {
                    PolitiqueConfidentialiteView()
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fondAvecGlitch()
    }

    // Efface tout ce que l'app a enregistré : souvenirs (photos comprises), quêtes, profil,
    // et les réglages gardés dans le téléphone. La page Quête recrée les quêtes et un
    // profil neuf (niveau 1) dès que la base est vide (remplirSiVide).
    private func supprimerLeCompte() {
        // Un par un plutôt que delete(model:) : les @Query des autres pages se mettent à jour
        for souvenir in (try? context.fetch(FetchDescriptor<Souvenir>())) ?? [] {
            context.delete(souvenir)
        }
        for quete in (try? context.fetch(FetchDescriptor<Quete>())) ?? [] {
            context.delete(quete)
        }
        for profil in (try? context.fetch(FetchDescriptor<Aventurier>())) ?? [] {
            context.delete(profil)
        }
        try? context.save()

        // Les réglages (AppStorage) reviennent à leur valeur de départ.
        // « souvenirsExemplesCharges » reste : sinon les souvenirs d'exemple reviendraient.
        let cles = ["explicationSpatialeVue", "explicationCognitiveVue",
                    "musiqueReposActive", "vibrations", "dureeQuete", "bienvenueVue"]
        for cle in cles {
            UserDefaults.standard.removeObject(forKey: cle)
        }

        retour()
    }
}

#Preview {
    ReglageView()
}
