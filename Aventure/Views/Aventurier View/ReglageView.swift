//
//  ReglageView.swift
//  Aventure
//
//  Created by apprenant84 on 07/12/2026.
//

import SwiftUI
import AudioToolbox

struct ReglageView: View {
    @AppStorage("vibrations") private var vibrations = true
    
    @State private var vm = ReglageViewModel()
    @Environment(\.scenePhase) private var scenePhase
    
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
                                
                            } label: {
                                ReglageLigneView(icon: "doc.text", tittle: "Politique de confidentialité")
                            }
                            
                            
                            
                        }
                        .background(Color.carteGlitch, in: RoundedRectangle(cornerRadius: 20))
                    }
                    
                }
            }
           Spacer()
        }
    }
}

#Preview {
    ReglageView()
}
