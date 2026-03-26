import Foundation
import AVFoundation

/// Manages sound packs and plays random clips from the active pack.
class SoundPlayer: NSObject {

    // All available packs bundled in Resources/Sounds/
    struct Pack {
        let name: String      // Display name
        let folder: String    // Subfolder under Resources/Sounds/
        let emoji: String
    }

    static let availablePacks: [Pack] = [
        Pack(name: "Pain",       folder: "Pain",       emoji: "😣"),
        Pack(name: "Meme",       folder: "Meme",       emoji: "🐸"),
        Pack(name: "Fart",       folder: "Fart",       emoji: "💨"),
        Pack(name: "Halo",       folder: "Halo",       emoji: "💀"),
        Pack(name: "WTF",        folder: "WTF",        emoji: "🤬"),
        Pack(name: "Gentleman",  folder: "Gentleman",  emoji: "🎩"),
        Pack(name: "Sexy",       folder: "Sexy",       emoji: "😏"),
        Pack(name: "Yamete",     folder: "Yamete",     emoji: "🙈"),
        Pack(name: "Creak",      folder: "Creak",      emoji: "🚪"),
    ]

    // Currently active pack index (persisted in UserDefaults)
    var currentPackIndex: Int {
        get { UserDefaults.standard.integer(forKey: "SoundPackIndex") }
        set {
            UserDefaults.standard.set(newValue, forKey: "SoundPackIndex")
            loadPack(at: newValue)
        }
    }

    var currentPack: Pack { SoundPlayer.availablePacks[currentPackIndex] }

    private var players: [AVAudioPlayer] = []
    private var lastIndex: Int = -1

    func preload() {
        loadPack(at: currentPackIndex)
    }

    private func loadPack(at index: Int) {
        let idx = max(0, min(index, SoundPlayer.availablePacks.count - 1))
        let pack = SoundPlayer.availablePacks[idx]
        let extensions = ["mp3", "aiff", "wav", "caf"]
        var urls: [URL] = []

        for ext in extensions {
            if let found = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "Sounds/\(pack.folder)") {
                urls.append(contentsOf: found)
            }
        }

        // Fallback: try Sounds/ root (legacy layout)
        if urls.isEmpty {
            for ext in extensions {
                if let found = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "Sounds") {
                    urls.append(contentsOf: found)
                }
            }
        }

        urls.sort { $0.lastPathComponent < $1.lastPathComponent }

        players = urls.compactMap { url -> AVAudioPlayer? in
            do {
                let p = try AVAudioPlayer(contentsOf: url)
                p.prepareToPlay()
                p.volume = 1.0
                return p
            } catch {
                print("[SoundPlayer] Failed to load \(url.lastPathComponent): \(error)")
                return nil
            }
        }
        lastIndex = -1
        print("[SoundPlayer] Pack '\(pack.name)' loaded \(players.count) sound(s)")
    }

    func playRandom() {
        guard !players.isEmpty else {
            print("[SoundPlayer] No sounds loaded!")
            return
        }
        var index: Int
        repeat {
            index = Int.random(in: 0..<players.count)
        } while index == lastIndex && players.count > 1

        lastIndex = index
        let player = players[index]
        if player.isPlaying { player.stop() }
        player.currentTime = 0
        player.play()
    }
}
