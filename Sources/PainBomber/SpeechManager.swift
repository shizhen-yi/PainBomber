import Foundation
import AVFoundation

@MainActor
final class SpeechManager: NSObject {
    static let shared = SpeechManager()

    private let synthesizer = AVSpeechSynthesizer()
    private var keepAlivePlayer: AVAudioPlayer?
    private var sessionActive = false
    private var pendingContinuation: CheckedContinuation<Void, Never>?

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    func beginBombingAudio() {
        activateAudioSession()
        startKeepAlive()
    }

    func endBombingAudio() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        if let cont = pendingContinuation {
            pendingContinuation = nil
            cont.resume()
        }
        stopKeepAlive()
        deactivateAudioSession()
    }

    func speakAndWait(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if let pending = pendingContinuation {
            pendingContinuation = nil
            pending.resume()
        }

        if !sessionActive { activateAudioSession() }

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = preferredChineseVoice()
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.02
        utterance.pitchMultiplier = 1.05
        utterance.volume = 1.0

        await withCheckedContinuation { continuation in
            self.pendingContinuation = continuation
            self.synthesizer.speak(utterance)
        }
    }

    func stopAll() {
        endBombingAudio()
    }

    private func preferredChineseVoice() -> AVSpeechSynthesisVoice? {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        let chineseVoices = allVoices.filter {
            $0.language.hasPrefix("zh") || $0.language.hasPrefix("cmn")
        }

        let qualityRank: (AVSpeechSynthesisVoiceQuality) -> Int = { q in
            switch q {
            case .premium: return 3
            case .enhanced: return 2
            default: return 1
            }
        }

        let sorted = chineseVoices.sorted { qualityRank($0.quality) > qualityRank($1.quality) }

        if let siri = sorted.first(where: {
            $0.identifier.lowercased().contains("siri")
        }) {
            return siri
        }

        if let best = sorted.first {
            return best
        }

        return AVSpeechSynthesisVoice(language: "zh-CN")
    }

    private func activateAudioSession() {
        guard !sessionActive else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.duckOthers]
            )
            try session.setActive(true, options: [])
            sessionActive = true
        } catch {
            print("[Speech] activate session failed:", error)
        }
    }

    private func deactivateAudioSession() {
        guard sessionActive else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setActive(false, options: [.notifyOthersOnDeactivation])
            sessionActive = false
        } catch {
            print("[Speech] deactivate session failed:", error)
        }
    }

    private func startKeepAlive() {
        if let player = keepAlivePlayer, player.isPlaying { return }
        if keepAlivePlayer == nil {
            let data = makeSilenceWAVData(durationSeconds: 1.0)
            do {
                let p = try AVAudioPlayer(data: data)
                p.numberOfLoops = -1
                p.volume = 0.01
                p.prepareToPlay()
                keepAlivePlayer = p
            } catch {
                print("[KeepAlive] init failed:", error)
                return
            }
        }
        keepAlivePlayer?.play()
    }

    private func stopKeepAlive() {
        keepAlivePlayer?.stop()
        keepAlivePlayer = nil
    }

    private func makeSilenceWAVData(durationSeconds: Double) -> Data {
        let sampleRate: UInt32 = 22050
        let bitsPerSample: UInt16 = 16
        let channels: UInt16 = 1
        let numSamples = UInt32(Double(sampleRate) * durationSeconds)
        let bytesPerSample = UInt32(bitsPerSample / 8)
        let dataSize = numSamples * UInt32(channels) * bytesPerSample
        let fileSize: UInt32 = 36 + dataSize

        var data = Data()
        data.append("RIFF".data(using: .ascii)!)
        data.append(withUnsafeBytes(of: fileSize.littleEndian) { Data($0) })
        data.append("WAVE".data(using: .ascii)!)
        data.append("fmt ".data(using: .ascii)!)
        data.append(withUnsafeBytes(of: UInt32(16).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: UInt16(1).littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: channels.littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: sampleRate.littleEndian) { Data($0) })
        let byteRate = sampleRate * UInt32(channels) * bytesPerSample
        data.append(withUnsafeBytes(of: byteRate.littleEndian) { Data($0) })
        let blockAlign = UInt16(channels) * UInt16(bytesPerSample)
        data.append(withUnsafeBytes(of: blockAlign.littleEndian) { Data($0) })
        data.append(withUnsafeBytes(of: bitsPerSample.littleEndian) { Data($0) })
        data.append("data".data(using: .ascii)!)
        data.append(withUnsafeBytes(of: dataSize.littleEndian) { Data($0) })
        data.append(Data(count: Int(dataSize)))
        return data
    }
}

extension SpeechManager: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            if let continuation = self.pendingContinuation {
                self.pendingContinuation = nil
                continuation.resume()
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            if let continuation = self.pendingContinuation {
                self.pendingContinuation = nil
                continuation.resume()
            }
        }
    }
}
