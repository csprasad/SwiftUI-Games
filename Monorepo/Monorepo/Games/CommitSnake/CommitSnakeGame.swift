//
//  CommitSnakeGame.swift
//  Monorepo
//
/// Created by `C S Prasad` on `30/01/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct CommitSnakeGame: View {
    @State private var engine = CommitSnakeEngine()
    @State private var gameLoopID = 0

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                Spacer().frame(height: 50)

                CommitGridView(engine: engine)
                    .layoutPriority(1)
                    .overlay(alignment: engine.state == .idle ? .bottom : .top) {
                        if engine.state == .idle {
                            GameStartView(
                                title: "COMMIT SNAKE",
                                instructions: "USE DIRECTION CONTROLS TO MOVE",
                                rules: [
                                    "COLLECT CHERRIES TO GROW",
                                    "AVOID HITTING YOURSELF",
                                    "COLLISION = GAME OVER"
                                ],
                                highScore: engine.highScore
                            )
                        } else if engine.state == .gameOver {
                            GameOverView(
                                state: engine.state,
                                score: engine.score,
                                highScore: engine.highScore
                            )
                        }
                    }
                    .onTapGesture {
                        handleTrigger()
                    }

                TrackballView(engine: engine, onFirstMove: handleTrigger)
                    .frame(height: 100)
                    .padding(.bottom, 20)
            }

            GlassEffectContainer {
                HStack {
                    HStack(alignment: .center, spacing: 4) {
                        Text("SCORE")
                            .font(.bungeeHeadline)
                            .foregroundStyle(.secondary)

                        Text("\(engine.score)")
                            .font(.retroGameHeadline)
                            .foregroundStyle(Color.green)
                    }

                    Spacer()

                    HStack(alignment: .center, spacing: 4) {
                        Text("BEST")
                            .font(.bungeeHeadline)
                            .foregroundStyle(.secondary)

                        Text("\(engine.highScore)")
                            .font(.retroGameHeadline)
                            .foregroundStyle(Color.orange)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .padding()
        }
        .task(id: gameLoopID) {
            while engine.state != .gameOver && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 150_000_000)
                if !Task.isCancelled {
                    engine.move()
                }
            }
        }
    }

    /// Handle a user trigger to start or restart the game.
    /// 
    /// If the engine is `.idle`, starts the game by invoking `engine.handleButtonTap()`.
    /// If the engine is `.gameOver`, restarts the game via `engine.handleButtonTap()` and
    /// increments `gameLoopID` to force recreation of the async game loop task.
    private func handleTrigger() {
        if engine.state == .idle {
            engine.handleButtonTap()
        } else if engine.state == .gameOver {
            engine.handleButtonTap()
            gameLoopID += 1 // restart the task loop
        }
    }
}

#Preview {
    CommitSnakeGame()
}
