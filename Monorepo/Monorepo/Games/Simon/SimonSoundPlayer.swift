//
//
//  SimonSoundPlayer.swift
//  Monorepo
//
/// Created by `C S Prasad` on `27/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import AVFoundation
import Foundation

// MARK: - Simon Sound

/// All AVAudioPlayer and AVAudioSession access is confined to `audioQueue`.
final class SimonSoundPlayer: @unchecked Sendable {

    private let audioQueue = DispatchQueue(
        label: "com.simon.audio",
        qos: .userInitiated
    )

    private let frequencies: [Double] = [
        261.63,
        329.63,
        392.00,
        523.25
    ]

    // Accessed exclusively on audioQueue.
    private var padPlayers: [AVAudioPlayer] = []
    private var failurePlayer: AVAudioPlayer?

    init() {
        // Setup is enqueued before any playback request can be enqueued.
        audioQueue.async { [weak self] in
            self?.configureAudio()
        }
    }

    // MARK: - Audio Setup

    private func configureAudio() {
        do {
            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .ambient,
                options: [.mixWithOthers]
            )
            try session.setActive(true)

            padPlayers = try frequencies.map { frequency in
                let player = try AVAudioPlayer(
                    data: makeWave(frequency: frequency, duration: 0.24)
                )
                player.volume = 0.65
                player.prepareToPlay()
                return player
            }

            let player = try AVAudioPlayer(
                data: makeWave(frequency: 130.81, duration: 0.42)
            )
            player.volume = 0.65
            player.prepareToPlay()
            failurePlayer = player
        } catch {
            print("Simon audio setup failed: \(error)")
        }
    }

    // MARK: - Playback

    func playPad(_ pad: Int) {
        guard (0..<4).contains(pad) else { return }

        audioQueue.async { [weak self] in
            guard let self,
                  self.padPlayers.indices.contains(pad) else {
                return
            }

            let player = self.padPlayers[pad]
            player.stop()
            player.currentTime = 0
            player.play()
        }
    }

    func playFailure() {
        audioQueue.async { [weak self] in
            guard let self, let player = self.failurePlayer else { return }

            // Prevent the last pad tone from overlapping the failure tone.
            self.padPlayers.forEach { $0.stop() }

            player.stop()
            player.currentTime = 0
            player.play()
        }
    }

    // MARK: - Generate WAV Audio

    private func makeWave(
        frequency: Double,
        duration: Double
    ) -> Data {
        let sampleRate: UInt32 = 44_100
        let sampleCount = Int(Double(sampleRate) * duration)
        var samples = Data(capacity: sampleCount * 2)

        for index in 0..<sampleCount {
            let time = Double(index) / Double(sampleRate)
            let attack = min(1, Double(index) / 220)
            let release = min(1, Double(sampleCount - index) / 440)
            let envelope = min(attack, release)

            let value = sin(2 * Double.pi * frequency * time)
                * 0.25
                * envelope

            var sample = Int16(value * Double(Int16.max)).littleEndian
            withUnsafeBytes(of: &sample) {
                samples.append(contentsOf: $0)
            }
        }

        var wave = Data()
        wave.append(contentsOf: Array("RIFF".utf8))
        appendLE(UInt32(36 + samples.count), to: &wave)
        wave.append(contentsOf: Array("WAVEfmt ".utf8))
        appendLE(UInt32(16), to: &wave)
        appendLE(UInt16(1), to: &wave) // PCM
        appendLE(UInt16(1), to: &wave) // Mono
        appendLE(sampleRate, to: &wave)
        appendLE(sampleRate * 2, to: &wave)
        appendLE(UInt16(2), to: &wave) // Block align
        appendLE(UInt16(16), to: &wave) // Bits per sample
        wave.append(contentsOf: Array("data".utf8))
        appendLE(UInt32(samples.count), to: &wave)
        wave.append(samples)

        return wave
    }

    private func appendLE<T: FixedWidthInteger>(
        _ value: T,
        to data: inout Data
    ) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) {
            data.append(contentsOf: $0)
        }
    }
}
