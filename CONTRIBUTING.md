# Contributing to SwiftUI Games

Thanks for your interest in contributing! This guide explains how to add a new game, improve an existing one, and follow the project's conventions.

---

## Adding a New Game

The project uses an enum-driven routing system. Adding a basic game involves three source files:

- `GameRoute.swift` - registration, metadata, and navigation.
- `YourGameEngine.swift` - game logic and state.
- `YourGameView.swift` - SwiftUI presentation.

### Step 1 - Register the game

Open `GameRoute.swift` and add a new case to `GameRoute`:

```swift
enum GameRoute: Hashable, Identifiable, CaseIterable {
    case commitSnake
    case dinoRun
    case yourNewGame
    // ...
}
```

**Important:** Append the newest game to the end of the enum's `CaseIterable` order. The home screen uses the last route as its featured game.

Games are automatically included in the home screen through `GameRoute.allCases`. No separate home-screen registration is required.

### Step 2 - Add game metadata

Update the `info` property with your game's details:

```swift
var info: GameInfo {
    switch self {
    case .yourNewGame:
        GameInfo(
            title: "Your Game",
            note: "A short description of the game.",
            icon: "gamecontroller",
            isAvailable: true
        )
    // Other cases...
    }
}
```

- `title` - Display name.
- `note` - Short description shown on the home screen.
- `icon` - SF Symbol used by the game list.
- `isAvailable` - Set to `false` for games that are not ready to play.

### Step 3 - Connect the destination

Add your game view to `destinationView()`:

```swift
@ViewBuilder
private func destinationView() -> some View {
    switch self {
    case .yourNewGame:
        YourGameView()
    // Other cases...
    }
}
```

Make sure all enum cases are handled in the switch.

### Step 4 - Create the game

Create a folder under `Games/`:

```text
Games/
└── YourGame/
    ├── YourGameEngine.swift
    └── YourGameView.swift
```

Keep game logic separate from presentation.

**Engine responsibilities**
- Game state and lifecycle.
- Scoring and high-score persistence.
- Input handling.
- Physics, movement, and collision detection.
- Game-specific rules and validation.

**View responsibilities**
- Rendering the game.
- Displaying the HUD and status.
- Handling SwiftUI gestures and input.
- Presenting shared game components.

---

## Game Architecture

### Game states

Every game uses the shared `GameState` enum:

```swift
enum GameState {
    case idle
    case playing
    case paused
    case won
    case gameOver
}
```

Use states according to the game's mechanics:

| State | Purpose |
|---|---|
| `idle` | Waiting for the player to start |
| `playing` | Game is active |
| `paused` | Game is temporarily suspended |
| `won` | Player has completed the objective |
| `gameOver` | The run has ended unsuccessfully |

Not every game needs every state. For example, a game without a win condition does not need to transition to `.won`.

Handle all cases when switching over `GameState`. Unsupported states should be handled explicitly rather than silently ignored.

### Engine example

```swift
import Observation

@Observable @MainActor
final class YourGameEngine {

    var state: GameState = .idle

    private(set) var score = 0

    func handleButtonTap() {
        switch state {
        case .idle, .gameOver, .won:
            restart()

        case .playing:
            // Handle game input.

        case .paused:
            break
        }
    }

    func update() {
        guard state == .playing else { return }

        // Update game logic.
    }

    private func restart() {
        score = 0
        state = .playing
    }
}
```

This is a starting point, not a complete game implementation. Adapt input handling and lifecycle transitions to the game's mechanics.

---

## Shared UI Components

Use the shared presentation components wherever they fit the game's lifecycle.

### GameStartView

Display the game's title, instructions, rules, and high score when the game is idle.

```swift
GameStartView(
    title: "YOUR GAME",
    instructions: "A SHORT GAME DESCRIPTION",
    rules: [
        "FIRST RULE",
        "SECOND RULE",
        "THIRD RULE"
    ],
    highScore: engine.highScore
)
```

### GameOverView

Use this when the player loses.

```swift
GameOverView(
    state: .gameOver,
    score: engine.score,
    highScore: engine.highScore
)
```

### GameWinView

Use this when the player wins. Customize the victory title, message, and button text when appropriate.

```swift
GameWinView(
    score: engine.score,
    highScore: engine.highScore,
    title: "LEVEL COMPLETE!",
    message: "GREAT JOB!",
    buttonText: "PLAY AGAIN"
)
```

These components handle presentation only. The parent game view remains responsible for user input, restarting, and state transitions.

---

## Game View Example

A simplified example of how a game view can present the shared components:

```swift
struct YourGameView: View {
    @State private var engine = YourGameEngine()

    var body: some View {
        ZStack {
            gameContent

            statusOverlay
        }
    }

    @ViewBuilder
    private var statusOverlay: some View {
        switch engine.state {
        case .idle:
            GameStartView(
                title: "YOUR GAME",
                instructions: "YOUR INSTRUCTIONS",
                highScore: engine.highScore
            )

        case .gameOver:
            GameOverView(
                state: .gameOver,
                score: engine.score,
                highScore: engine.highScore
            )

        case .won:
            GameWinView(
                score: engine.score,
                highScore: engine.highScore
            )

        case .playing, .paused:
            EmptyView()
        }
    }
}
```

This example focuses on presentation. Implement game-specific input, restart handling, pause behavior, and update loops in the appropriate places.

---

## Game Checklist

Before submitting a new game, verify the following:

- [ ] Registered in `GameRoute`.
- [ ] Added to the end of the route order if it is the newest game.
- [ ] Game metadata and destination are configured.
- [ ] Game logic is separated from SwiftUI presentation.
- [ ] Uses the shared `GameState` lifecycle.
- [ ] Handles applicable state transitions correctly.
- [ ] Has a working restart mechanism.
- [ ] Uses shared start, game-over, and win components where applicable.
- [ ] Displays score and high score when relevant.
- [ ] Handles safe areas and different device sizes.
- [ ] Handles screen disappearance and cancels active tasks.
- [ ] Includes a working `#Preview`.
- [ ] Tested on a simulator or physical device.

---

## Code Style

- **Engine vs. View:** Keep game logic in the engine and presentation in views.
- **Naming:** Prefer descriptive names such as `GameEngine` and `GameView`.
- **State:** Use `@Observable` for game engines and `@State` for owning observable instances in views.
- **Concurrency:** Use structured concurrency and cancellable tasks for asynchronous game operations.
- **Performance:** Avoid unnecessary view updates and expensive work on the main actor.
- **Components:** Reuse shared UI components instead of duplicating presentation code.
- **Scope:** Keep implementations focused. Avoid unnecessary dependencies and abstractions.

---

## Reporting Bugs

When reporting a bug, include:

- iOS version and device model.
- Steps to reproduce.
- Expected behavior.
- Actual behavior.
- Screenshot or screen recording, if possible.

---

## Pull Request Process

1. Fork the repository.
2. Create a feature branch:

   `git checkout -b game/your-game-name`

3. Implement and test your changes.
4. Commit with a descriptive message:

   `git commit -m "Add YourGame"`

5. Push your branch:

   `git push origin game/your-game-name`

6. Open a pull request with:
   - A clear description of the changes.
   - Screenshots or a GIF showing the game.
   - Any relevant implementation notes.

Keep pull requests focused and avoid unrelated changes.

---

## Resources

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [SF Symbols](https://developer.apple.com/sf-symbols/)
- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)

---

Thanks for contributing to SwiftUI Games!