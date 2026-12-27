//
//
//  SimonView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `26/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct SimonView: View {

    @Environment(\.colorScheme) private var colorScheme
    @State private var engine = SimonEngine()

    private let padColors: [Color] = [
        Color(red: 0.18, green: 0.72, blue: 0.35),
        Color(red: 0.92, green: 0.20, blue: 0.22),
        Color(red: 0.96, green: 0.76, blue: 0.16),
        Color(red: 0.18, green: 0.43, blue: 0.90)
    ]

    private let activePadColors: [Color] = [
        Color(red: 0.72, green: 1.00, blue: 0.76),
        Color(red: 1.00, green: 0.72, blue: 0.73),
        Color(red: 1.00, green: 0.94, blue: 0.65),
        Color(red: 0.72, green: 0.83, blue: 1.00)
    ]

    var body: some View {
        VStack(spacing: 0) {
            hud

            Spacer(minLength: 24)

            gameBoard
                .padding(.horizontal, 24)

            Spacer(minLength: 24)

            Text(engine.isShowingSequence ? "WATCH THE SEQUENCE" : "REPEAT THE SEQUENCE")
                .font(.retroGameHeadline)
                .foregroundStyle(.primary.opacity(0.6))
                .opacity(engine.state == .playing ? 1 : 0)

            Spacer(minLength: 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colorScheme == .dark ? Color.black : Color.white)
        .overlay {
            startAndGameOverOverlay
        }
        .onDisappear {
            engine.resetForDisappearance()
        }
    }

    private var hud: some View {
        GlassEffectContainer {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("BEST")
                        .font(.retroGameBody)
                    Text("\(engine.highScore)")
                        .font(.retroGameTitle3)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 5) {
                    Text("SCORE")
                        .font(.retroGameBody)
                    Text("\(engine.score)")
                        .font(.retroGameTitle3)
                        .contentTransition(.numericText())
                }
            }
            .foregroundStyle(.primary.opacity(0.75))
            .padding()
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }

    @ViewBuilder
    private var startAndGameOverOverlay: some View {
        switch engine.state {
        case .idle:
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        engine.handleButtonTap()
                    }

                VStack {
                    Spacer()

                    GameStartView(
                        title: "SIMON",
                        instructions: "WATCH THE LIGHTS. REPEAT THE SEQUENCE.",
                        rules: [
                            "REMEMBER THE COLOURS",
                            "REPEAT THE SEQUENCE",
                            "ONE MISTAKE = GAME OVER"
                        ],
                        highScore: engine.highScore
                    )
                    .padding(.bottom, 100)
                    .allowsHitTesting(false)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

        case .gameOver:
            ZStack {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        engine.handleButtonTap()
                    }

                GameOverView(
                    state: .gameOver,
                    score: engine.score,
                    highScore: engine.highScore
                )
                .allowsHitTesting(false)
            }

        case .playing, .paused, .won:
            EmptyView()
        }
    }
    private var gameBoard: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 14
            let side = min(
                (geometry.size.width - spacing) / 2,
                (geometry.size.height - spacing) / 2
            )

            VStack(spacing: spacing) {
                HStack(spacing: spacing) {
                    pad(index: 0)
                    pad(index: 1)
                }

                HStack(spacing: spacing) {
                    pad(index: 2)
                    pad(index: 3)
                }
            }
            .frame(
                width: side * 2 + spacing,
                height: side * 2 + spacing
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 440)
    }

    private func pad(index: Int) -> some View {
        SimonPadView(
            index: index,
            color: padColors[index],
            activeColor: activePadColors[index],
            isActive: engine.activePad == index,
            isEnabled: engine.state == .playing && !engine.isShowingSequence
        ) {
            engine.handlePadTap(index)
        }
    }
}
