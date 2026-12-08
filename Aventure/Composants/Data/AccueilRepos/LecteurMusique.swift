//
//  LecteurMusique.swift
//  Aventure
//
//  Joue une musique d'ambiance en boucle (fichier .wav du dossier « Sons »).
//  Le .wav boucle sans coupure ; un .mp3 ajouterait un petit silence à chaque tour.
//

import AVFoundation

// Tout le travail audio se fait sur « fileAudio », un fil à part :
// iOS peut mettre du temps à répondre (setCategory, setActive, prepareToPlay),
// et l'écran se figerait si on attendait sur le fil principal.
// nonisolated : la classe n'est pas liée au fil principal (réglage MainActor du projet).
// @unchecked Sendable : on promet que lecteur et actif ne sont touchés QUE sur fileAudio.
nonisolated final class LecteurMusique: @unchecked Sendable {
    private let fichier: String
    private let volume: Float
    private var lecteur: AVAudioPlayer?

    // true tant que la musique doit jouer (sert à ne pas couper une musique relancée pendant son fondu)
    private var actif = false

    // Le fil à part pour l'audio
    private let fileAudio = DispatchQueue(label: "LecteurMusique")

    init(fichier: String, volume: Float = 0.6) {
        self.fichier = fichier
        self.volume = volume
    }

    // Lance la musique avec un fondu d'entrée
    func jouer() {
        fileAudio.async { [self] in
            actif = true
            guard let lecteur = preparer() else { return }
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
                if self?.actif == false { lecteur.pause() }
            }
        }
    }

    // Charge le fichier une seule fois (appelée seulement sur fileAudio)
    private func preparer() -> AVAudioPlayer? {
        if let lecteur { return lecteur }
        guard let url = Bundle.main.url(forResource: fichier, withExtension: "wav") else {
            print("Musique introuvable : \(fichier).wav")
            return nil
        }
        // .ambient : respecte le mode silencieux et laisse jouer la musique des autres apps
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        try? AVAudioSession.sharedInstance().setActive(true)
        lecteur = try? AVAudioPlayer(contentsOf: url)
        lecteur?.numberOfLoops = -1 // -1 = boucle infinie
        lecteur?.prepareToPlay()
        return lecteur
    }
}
