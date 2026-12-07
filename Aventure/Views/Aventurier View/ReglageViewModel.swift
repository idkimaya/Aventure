//
//  ReglageViewModel.swift
//  Aventure
//
//  Created by apprenant84 on 07/12/2026.
//

import Foundation
//import UserNotifications
import Photos
import UIKit

@Observable
class ReglageViewModel {
    
//    var statutNotifications: String = "Vérification..."
    var statutPhotos: String = "En cours..."

   
    func verifierAutorisations() {
//        verifierNotifications()
        verifierPhotos()
    }

  
//    private func verifierNotifications() {
//        UNUserNotificationCenter.current().getNotificationSettings { settings in
//            DispatchQueue.main.async {
//                switch settings.authorizationStatus {
//                case .authorized, .provisional, .ephemeral:
//                    self.statutNotifications = "Activées"
//                case .denied:
//                    self.statutNotifications = "Désactivées"
//                case .notDetermined:
//                    self.statutNotifications = "Non demandées"
//                @unknown default:
//                    self.statutNotifications = "Inconnu"
//                }
//            }
//        }
//    }

    
    private func verifierPhotos() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized:
            statutPhotos = "Accès complet"
        case .limited:
            statutPhotos = "Accès limité"
        case .denied, .restricted:
            statutPhotos = "Refusé"
        case .notDetermined:
            statutPhotos = "Non demandé"
        @unknown default:
            statutPhotos = "Inconnu"
        }
    }
    
    func ouvrirReglagesiPhone() {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        }
}
