//
//  SealCatchEngine.swift
//  Monorepo
//
/// Created by `alishapckg` on `12/18/26`

import SwiftUI
import Observation

// MARK: - Game Model

/// Kinds of emoji items that fall from the top of the stage.
enum SealCatchItemKind {
    case fish
    case star
    case ice
}

/// A falling emoji item. `speedMultiplier` keeps each drop slightly unpredictable.
struct SealCatchItem: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let kind: SealCatchItemKind
    var size: CGFloat
    var rotation: Double
    var angularVelocity: Double
    var speedMultiplier: CGFloat
}


// MARK: - Game Engine
/// Main game logic controller handling movement, spawning, collisions and scoring.
@Observable @MainActor
final class SealCatchEngine {

    // MARK: - Game State
    var state: GameState = .idle
    var stageSize: CGSize = .zero

    // MARK: - Player
    var sealX: CGFloat = 0
    var targetX: CGFloat = 0

    // MARK: - Falling Items
    var items: [SealCatchItem] = []

    // MARK: - Scoring
    /// Single counter used everywhere: HUD, progress, record and win condition.
    var fishCaught: Int = 0
    var highScore: Int = UserDefaults.standard.integer(forKey: "seal_catch_high_score")
    var iceCaught: Int = 0

    // MARK: - Constants & Tuning
    private let sealHalfWidth: CGFloat = 42
    private let baseSpeed: CGFloat = 220
    private let spawnTop: CGFloat = -30
    let goalFish = 100

    private var spawnTimer: CGFloat = 0.5
    private var isTouching = false

    // MARK: - Interaction Handler

    /// Tracks a new drag gesture. Only its first touch may start/restart the
    /// game, so the drag that caused a game over cannot restart it immediately.
    /// - Parameters:
    ///   - x: Pointer location in stage coordinates.
    ///   - width: Stage width used to clamp the target position.
    func handlePointerDown(at x: CGFloat, width: CGFloat) {
        let isFirstTouch = !isTouching
        isTouching = true

        guard isFirstTouch || state == .playing else { return }

        handlePointer(at: x, width: width)
    }

    /// Marks the end of the current drag gesture.
    func handlePointerUp() {
        isTouching = false
    }

    /// Starts/restarts the game in `idle`, `won` or `gameOver`, and slides the seal
    /// toward the finger while `playing`.
    private func handlePointer(at x: CGFloat, width: CGFloat) {
        switch state {
        case .idle, .gameOver, .won:
            restart()

        case .playing:
            targetX = min(max(x, 40), max(width - 40, 40))

        case .paused:
            break
        }
    }

    // MARK: - Core Game Loop

    /// Advances the simulation by a fixed ~60 FPS step when playing and laid out.
    /// Updates seal movement, spawns new items, then resolves falling and collisions.
    func update() {
        guard state == .playing, stageSize != .zero else { return }

        let dt: CGFloat = 0.016

        moveSeal(dt: dt)
        spawnIfNeeded(dt: dt)
        updateItems(dt: dt)
    }

    /// Eases the seal toward the last pointer position, clamped to the stage.
    private func moveSeal(dt: CGFloat) {
        let maxX = max(stageSize.width - 40, 40)
        targetX = min(max(targetX, 40), maxX)

        let distance = targetX - sealX
        sealX += distance * min(1, dt * 14)
        sealX = min(max(sealX, 40), maxX)
    }

    // MARK: - Spawning Logic

    /// Difficulty grows with every caught fish and caps at the 100-fish goal.
    private var difficulty: Double {
        min(Double(fishCaught) / Double(goalFish), 1)
    }

    /// Falling speed ramps from `baseSpeed` to `baseSpeed + 240` at the 100-fish goal.
    private var currentSpeed: CGFloat {
        baseSpeed + CGFloat(difficulty) * 240
    }

    /// Spawns a weighted random item when the timer elapses.
    /// Fish are most common, stars grant bonus fish, ice is the only hazard.
    private func spawnIfNeeded(dt: CGFloat) {
        spawnTimer -= dt
        guard spawnTimer <= 0 else { return }

        let roll = Int.random(in: 0..<100)
        let kind: SealCatchItemKind
        if roll < 68 {
            kind = .fish
        } else if roll < 84 {
            kind = .star
        } else {
            kind = .ice
        }

        let minX: CGFloat = 30
        let maxX = max(stageSize.width - 30, minX + 1)

        let difficulty = self.difficulty
        let size: CGFloat
        switch kind {
        case .fish: size = CGFloat.random(in: 28...40)
        case .star: size = CGFloat.random(in: 30...42)
        case .ice: size = CGFloat.random(in: 34...48)
        }

        let angularVelocity = (25 + difficulty * 180) *
            (Bool.random() ? 1 : -1)

        // Each item falls at its own speed; the spread widens with difficulty.
        let spread: CGFloat = 0.12 + CGFloat(difficulty) * 0.18
        let speedMultiplier = CGFloat.random(in: 1 - spread...1 + spread)

        items.append(SealCatchItem(
            x: CGFloat.random(in: minX...maxX),
            y: spawnTop,
            kind: kind,
            size: size,
            rotation: Double.random(in: 0...360),
            angularVelocity: angularVelocity,
            speedMultiplier: speedMultiplier
        ))

        spawnTimer = max(0.32, 0.85 - CGFloat(difficulty) * 0.5)
    }

    // MARK: - Collision & Scoring

    /// Moves and rotates every item, resolves catches at the seal hitbox and
    /// removes items that leave the stage. Missing an item has no penalty.
    private func updateItems(dt: CGFloat) {
        let catchY = stageSize.height - 98
        let fallingSpeed = currentSpeed

        for i in items.indices.reversed() {
            guard state == .playing else { return }

            items[i].y += fallingSpeed * items[i].speedMultiplier * dt
            items[i].rotation = (items[i].rotation + items[i].angularVelocity * dt)
                .truncatingRemainder(dividingBy: 360)

            let item = items[i]
            let catchWidth = sealHalfWidth + item.size * 0.2

            if abs(item.y - catchY) < 22,
               abs(item.x - sealX) < catchWidth {
                items.remove(at: i)
                collect(item)
                continue
            }

            // Missing a fish/star costs nothing - only ice is dangerous.
            if item.y > stageSize.height + 30 {
                items.remove(at: i)
            }
        }
    }

    /// Applies the rules for one caught item: fish `+1`, star `+3`, ice `-1`
    /// plus a permanent strike. Three ice catches lose, 100 fish win.
    private func collect(_ item: SealCatchItem) {
        switch item.kind {
        case .fish:
            fishCaught = min(goalFish, fishCaught + 1)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .star:
            fishCaught = min(goalFish, fishCaught + 3)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .ice:
            fishCaught = max(0, fishCaught - 1)
            iceCaught += 1
            UINotificationFeedbackGenerator().notificationOccurred(.error)

            if iceCaught >= 3 {
                endGame(as: .gameOver)
                return
            }
        }

        if fishCaught >= goalFish {
            endGame(as: .won)
        }
    }

    // MARK: - Lifecycle

    /// Resets the world, score and strikes, then enters the playing state.
    private func restart() {
        items = []
        fishCaught = 0
        iceCaught = 0
        spawnTimer = 0.5

        sealX = stageSize.width / 2
        targetX = sealX

        state = .playing
    }

    /// Ends the run, records a new high score and triggers the matching haptic feedback..
    /// - Parameter result: The final game state (`.won` or `.gameOver`).
    private func endGame(as result: GameState) {
        guard state == .playing else { return }

        state = result

        if fishCaught > highScore {
            highScore = fishCaught
            UserDefaults.standard.set(highScore, forKey: "seal_catch_high_score")
        }

        if result == .won {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
}
