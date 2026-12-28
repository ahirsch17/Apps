import AVFoundation

/// Short sounds for the TV. They follow the phone's silent switch.
@MainActor
enum Sounds {
    enum Name: String { case suspense, found, miss, assassin, win }

    private static var players: [Name: AVAudioPlayer] = [:]

    static func play(_ name: Name) {
        if players[name] == nil {
            try? AVAudioSession.sharedInstance().setCategory(.ambient)
            players[name] = Bundle.main.url(forResource: name.rawValue, withExtension: "wav").flatMap { try? AVAudioPlayer(contentsOf: $0) }
        }
        players[name]?.currentTime = 0
        players[name]?.play()
    }
}
