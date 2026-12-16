import AVFoundation
import Foundation

/// Pronunciation by text-to-speech. The original app's single most
/// repeated complaint was pronunciation audio that would not play
/// (2018-2026 reviews). With no audio files to break, TTS always
/// works, offline, in English and Japanese.
@MainActor
final class SpeechService: NSObject, ObservableObject {
    @Published private(set) var speakingID: String?

    private let synthesizer = AVSpeechSynthesizer()
    /// Identity of the utterance we most recently started, so a stale
    /// didCancel from the previous utterance cannot clear the
    /// indicator for the one now playing.
    private var currentUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// Speak `text` in the given language ("en-US" / "ja-JP").
    /// Tapping the same button again stops playback.
    func speak(_ text: String, language: String, id: String) {
        if speakingID == id {
            stop()
            return
        }
        // Playback category so pronunciation is audible even with the
        // silent switch on — part of why users thought audio was broken.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio)
        try? session.setActive(true)

        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = 0.45
        currentUtterance = utterance
        speakingID = id
        synthesizer.speak(utterance)
    }

    func stop() {
        currentUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        speakingID = nil
        deactivateSession()
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance()
            .setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Called from the delegate when an utterance ends; only the
    /// current utterance may clear the indicator.
    fileprivate func utteranceEnded(_ utterance: AVSpeechUtterance) {
        guard utterance === currentUtterance else { return }
        currentUtterance = nil
        speakingID = nil
        deactivateSession()
    }
}

extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer,
                                       didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.utteranceEnded(utterance)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer,
                                       didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.utteranceEnded(utterance)
        }
    }
}
