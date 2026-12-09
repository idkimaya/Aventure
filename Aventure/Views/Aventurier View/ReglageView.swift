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
    @Query private var profils: [Aventurier]
    @State private var afficherAlerteSuppression = false
    //pour supp le compte
    
    var body: some View {
        ZStack{
            Color.fondGlitch
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24){
                Text("Réglages")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.white)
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
                    }.alert("Voulez vous vraiment supprimer votre compte ?", isPresented: $afficherAlerteSuppression) {
                        Button("Annuler", role: .cancel) {}
                        Button("Confirmer", role: .destructive) {
                        }
                    } message: {
                        Text("Tes données sont effacées.")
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
    }
}

#Preview {
    ReglageView()
}
