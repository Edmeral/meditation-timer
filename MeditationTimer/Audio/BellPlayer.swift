import Foundation
import AVFoundation

@MainActor
final class BellPlayer {
    private var player: AVAudioPlayer?

    init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "bell", withExtension: "mp3") else {
            print("bell.mp3 missing from bundle")
            return
        }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
        } catch {
            print("Failed to load bell: \(error)")
        }
    }

    func ring() {
        guard let player else { return }
        player.currentTime = 0
        player.play()
    }
}
