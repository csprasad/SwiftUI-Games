//
//
//  GameWinView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `28/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct GameWinView: View {
    let title: String
    let score: Int?
    let highScore: Int?
    let message: String
    let buttonText: String

    var body: some View {
        VStack(spacing: 14) {
            Text(title)
                .font(.retroGameTitle3)
                .foregroundStyle(ThemeGradient.accentVertical)
                .multilineTextAlignment(.center)

            Text("YOU WON!")
                .font(.retroGameHeadline)
                .foregroundStyle(.primary.opacity(0.8))

            if score != nil || highScore != nil {
                HStack(spacing: 24) {
                    if let score {
                        scoreItem("SCORE", value: score)
                    }

                    if let highScore {
                        scoreItem("BEST", value: highScore)
                    }
                }
            }

            Text(message)
                .font(.retroGameBody)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)

            Text(buttonText)
                .font(.retroGameBody)
                .foregroundStyle(.primary)
                .tracking(1)
                .multilineTextAlignment(.center)
                .phaseAnimator([false, true]) { content, phase in
                    content.opacity(phase ? 1 : 0.15)
                } animation: { _ in
                    .linear(duration: 0.40)
                }
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 30)
        .frame(maxWidth: 340)
        .glassEffect(
            .regular,
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }

    private func scoreItem(_ title: String, value: Int) -> some View {
        VStack(spacing: 5) {
            Text(title)
                .font(.retroGameBody)
                .foregroundStyle(.secondary)

            Text(value.formatted())
                .font(.retroGameTitle3)
                .foregroundStyle(.primary)
        }
    }
}

#Preview {
    GameWinView(
        title: "SEAL-EBRATION TIME!",
        score: 90,
        highScore: 90,
        message: "SEAL'S TUMMY SAYS ENOUGH!",
        buttonText: "TAP TO FEED ANOTHER SEAL"
    )
}
