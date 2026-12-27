//
//
//  GameStartView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `27/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

/// Shared start screen. Each game provides its own instructions and rules.
struct GameStartView: View {
    let title: String
    let instructions: String
    let rules: [String]
    let highScore: Int

    var body: some View {
        ZStack {
            Color.black.opacity(0.44)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 22) {
                VStack(spacing: 9) {
                    Text(title)
                        .font(.retroGaming(size: 30))
                        .foregroundStyle(ThemeGradient.accentVertical)

                    Text(instructions)
                        .font(.retroGameHeadline)
                        .foregroundStyle(.primary.opacity(0.7))
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 10) {
                    scoreRow

                    if !rules.isEmpty {
                        Rectangle()
                            .fill(.primary.opacity(0.12))
                            .frame(height: 1)

                        VStack(spacing: 7) {
                            ForEach(
                                Array(stride(from: 0, to: rules.count, by: 2)),
                                id: \.self
                            ) { index in
                                Text(
                                    rules[index..<min(index + 2, rules.count)]
                                        .joined(separator: " · ")
                                )
                                .font(.retroGameBody)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 15)

                Text("TAP TO START")
                    .font(.retroGameHeadline)
                    .foregroundStyle(.primary)
                    .phaseAnimator([false, true]) { content, phase in
                        content.opacity(phase ? 1 : 0.15)
                    } animation: { _ in
                        .linear(duration: 0.4)
                    }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 26)
            .frame(maxWidth: 360)
            .glassEffect(
                .regular,
                in: RoundedRectangle(cornerRadius: 28, style: .continuous)
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(false)
    }

    private var scoreRow: some View {
        HStack {
            Text("BEST SCORE")
                .font(.retroGameBody)
                .foregroundStyle(.secondary)

            Spacer()

            Text(highScore.formatted())
                .font(.retroGaming(size: 27))
                .foregroundStyle(Color.orange)
        }
    }
}
