//
//  GameOverView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `31/01/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

/// Shared idle and game-over presentation.
/// The containing game view remains responsible for handling taps.
struct GameOverView: View {
    let state: GameState
    var score: Int = 0
    var highScore: Int = 0

    private var isGameOver: Bool {
        state == .gameOver
    }

    var body: some View {
        ZStack {
            // Dim the gameplay scene so the overlay becomes the visual focus.
            Color.black.opacity(0.44)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 22) {
                VStack(spacing: 9) {
                    if isGameOver {
                        Text("GAME OVER")
                            .font(.retroGaming(size: 38))
                            .foregroundStyle(ThemeGradient.accentVertical)
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    } else {
                        Text("READY?")
                            .font(.retroGaming(size: 34))
                            .foregroundStyle(ThemeGradient.accentVertical)
                    }

                    Text(isGameOver ? "NICE TRY. ONE MORE?" : "TAP WHEN YOU'RE READY")
                        .font(.retroGameHeadline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    scoreRow(
                        title: isGameOver ? "YOUR SCORE" : "BEST SCORE",
                        value: isGameOver ? score : highScore,
                        isEmphasized: true
                    )

                    if isGameOver {
                        Rectangle()
                            .fill(.primary.opacity(0.12))
                            .frame(height: 1)

                        scoreRow(
                            title: "BEST SCORE",
                            value: highScore,
                            isEmphasized: false
                        )
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .background(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                Text(isGameOver ? "TAP TO RESTART" : "TAP TO START")
                    .font(.retroGameHeadline)
                    .foregroundStyle(.primary.opacity(0.85))
                    .padding(.top, 2)
                    .phaseAnimator([false, true]) { content, phase in
                        content.opacity(phase ? 1 : 0.15)
                    } animation: { _ in
                        .linear(duration: 0.40)
                    }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 26)
            .frame(maxWidth: 340)
            .glassEffect(
                .regular,
                in: RoundedRectangle(cornerRadius: 28, style: .continuous)
            )
            .accessibilityElement(children: .combine)
            .animation(.spring(response: 0.4, dampingFraction: 0.86), value: isGameOver)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func scoreRow(
        title: String,
        value: Int,
        isEmphasized: Bool
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.retroGameBody)
                .foregroundStyle(.secondary)

            Spacer(minLength: 12)

            Text(value.formatted())
                .font(isEmphasized ? .retroGaming(size: 27) : .retroGameTitle)
                .foregroundStyle(isEmphasized ? Color.orange : .primary)
                .contentTransition(.numericText())
        }
    }
}
