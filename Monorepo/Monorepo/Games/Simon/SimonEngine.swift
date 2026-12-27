//
//
//  SimonEngine.swift
//  Monorepo
//
/// Created by `C S Prasad` on `26/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import Observation
import UIKit

@Observable @MainActor
final class SimonEngine {

    // MARK: - Game State

    var state: GameState = .idle
    private(set) var sequence: [Int] = []
    private(set) var activePad: Int?
    private(set) var isShowingSequence = false

    // MARK: - Score

    private(set) var score = 0
    private(set) var highScore = UserDefaults.standard.integer(
        forKey: "simon_high_score"
    )

    // MARK: - Private Properties

    private var inputIndex = 0
    private var playbackTask: Task<Void, Never>?
    private let sound = SimonSoundPlayer()

    // MARK: - Input

    /// Starts or restarts the game.
    func handleButtonTap() {
        guard state == .idle || state == .gameOver else { return }

        stopPlayback()

        sequence = [Int.random(in: 0..<4)]
        score = 0
        inputIndex = 0
        state = .playing

        playNextSequence()
    }

    /// Handles a player's colour selection.
    func handlePadTap(_ pad: Int) {
        guard state == .playing,
              !isShowingSequence,
              (0..<4).contains(pad),
              sequence.indices.contains(inputIndex) else {
            return
        }

        sound.playPad(pad)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        guard sequence[inputIndex] == pad else {
            endGame()
            return
        }

        inputIndex += 1

        // The player completed the entire sequence.
        guard inputIndex == sequence.count else { return }

        score += 1
        updateHighScore()

        sequence.append(Int.random(in: 0..<4))
        inputIndex = 0

        playNextSequence()
    }

    // MARK: - Sequence Playback

    private func playNextSequence() {
        playbackTask?.cancel()

        isShowingSequence = true
        activePad = nil

        playbackTask = Task { [weak self] in
            await self?.playSequence()
        }
    }

    private func playSequence() async {
        do {
            try await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled, state == .playing else { return }

            let currentSequence = sequence

            for pad in currentSequence {
                guard !Task.isCancelled, state == .playing else { return }

                activePad = pad
                sound.playPad(pad)

                try await Task.sleep(nanoseconds: 350_000_000)
                guard !Task.isCancelled, state == .playing else { return }

                activePad = nil
                try await Task.sleep(nanoseconds: 180_000_000)
            }

            guard !Task.isCancelled, state == .playing else { return }

            activePad = nil
            isShowingSequence = false
            playbackTask = nil
        } catch {
            // Cancellation is handled by stopPlayback().
        }
    }

    // MARK: - Game Lifecycle

    /// Stops pending playback and returns the game to its idle state.
    /// Called when the game screen disappears.
    func resetForDisappearance() {
        stopPlayback()
        sequence.removeAll()
        inputIndex = 0
        score = 0
        state = .idle
    }

    private func stopPlayback() {
        playbackTask?.cancel()
        playbackTask = nil
        activePad = nil
        isShowingSequence = false
    }

    private func endGame() {
        guard state == .playing else { return }

        stopPlayback()
        state = .gameOver

        updateHighScore()
        sound.playFailure()

        UINotificationFeedbackGenerator()
            .notificationOccurred(.error)
    }

    private func updateHighScore() {
        guard score > highScore else { return }

        highScore = score
        UserDefaults.standard.set(highScore, forKey: "simon_high_score")
    }
}
