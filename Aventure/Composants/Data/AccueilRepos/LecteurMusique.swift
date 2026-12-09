//
//  LecteurMusique.swift
//  Aventure
//
//  Joue une musique d'ambiance en boucle (fichier du dossier « Sons »).
//  Le .wav boucle sans coupure ; un .mp3 ajoute un petit silence à chaque tour.
//  Utilisé sur l'écran repos (MusiqueRepos.wav) et pendant la quête (MusiqueAventure.mp3).
//  Les deux continuent quand le téléphone est verrouillé : voir enArrierePlan.
//

import AVFoundation

// Tout le travail audio se fait sur « fileAudio », un fil à part :
// iOS peut mettre du temps à répondre (setCategory, setActive, prepareToPlay),
// et l'écran se figerait si on attendait sur le fil principal.
// nonisolated : la classe n'est pas liée au fil principal (réglage MainActor du projet).
// @unchecked Sendable : on promet que lecteur et actif ne sont touchés QUE sur fileAudio.
nonisolated final class LecteurMusique: @unchecked Sendable {
    private let fichier: String
    private let extensionFichier: String
    private let volume: Float
    private var lecteur: AVAudioPlayer?

    // true = la musique continue quand le téléphone est verrouillé (quête et repos).
    // false = musique d'ambiance : elle respecte le mode silencieux et se coupe au verrouillage.
    private let enArrierePlan: Bool

    // true tant que la musique doit jouer (sert à ne pas couper une musique relancée pendant son fondu)
    private var actif = false

    // Le fil à part pour l'audio
    private let fileAudio = DispatchQueue(label: "LecteurMusique")

    init(fichier: String, extensionFichier: String = "wav", volume: Float = 0.6, enArrierePlan: Bool = false) {
        self.fichier = fichier
        self.extensionFichier = extensionFichier
        self.volume = volume
        self.enArrierePlan = enArrierePlan
    }

    // Lance la musique avec un fondu d'entrée
    func jouer() {
        fileAudio.async { [self] in
            actif = true
            guard let lecteur = preparer() else { return }
            // Le réglage audio est commun à toute l'app : on remet celui de CETTE musique
            // à chaque lancement (la musique de repos et celle de la quête n'ont pas le même)
            regleSessionAudio()
            if !lecteur.isPlaying {
                lecteur.volume = 0
                lecteur.play()
            }
            lecteur.setVolume(volume, fadeDuration: 1.5)
        }
    }

    // Coupe la musique avec un fondu de sortie (elle reprendra au même endroit)
    func arreter() {
        fileAudio.async { [self] in
            actif = false
            guard let lecteur, lecteur.isPlaying else { return }
            lecteur.setVolume(0, fadeDuration: 0.6)
            fileAudio.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                guard let self, !actif else { return }
                lecteur.pause()
                // Musique finie : on rend la main, la musique des autres apps peut reprendre
                if enArrierePlan {
                    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                }
            }
        }
    }

    // Charge le fichier une seule fois (appelée seulement sur fileAudio)
    private func preparer() -> AVAudioPlayer? {
        if let lecteur { return lecteur }
        guard let url = Bundle.main.url(forResource: fichier, withExtension: extensionFichier) else {
            print("Musique introuvable : \(fichier).\(extensionFichier)")
            return nil
        }
        lecteur = try? AVAudioPlayer(contentsOf: url)
        lecteur?.numberOfLoops = -1 // -1 = boucle infinie
        lecteur?.prepareToPlay()
        return lecteur
    }

    // Le réglage audio de l'app (appelée seulement sur fileAudio) :
    //  - .playback : continue téléphone verrouillé (besoin de « audio » dans Aventure-Info.plist),
    //    joue même en mode silencieux et met en pause la musique des autres apps ;
    //  - .ambient : respecte le mode silencieux et laisse jouer la musique des autres apps.
    private func regleSessionAudio() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(enArrierePlan ? .playback : .ambient)
        try? session.setActive(true)
    }
}
