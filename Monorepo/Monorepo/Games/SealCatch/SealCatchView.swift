//
//  SealCatchView.swift
//  Monorepo
//
/// Created by `alishapckg` on `12/18/26`

import SwiftUI

struct SealCatchView: View {
    @State private var engine = SealCatchEngine()

    var body: some View {
        GeometryReader { geo in
            gameScene(in: geo.size)
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                .blur(radius: engine.state == .idle ? 8 : 0)
                .onGeometryChange(for: CGSize.self) { proxy in
                    proxy.size
                } action: { newSize in
                    if engine.sealX == 0 {
                        engine.sealX = newSize.width / 2
                        engine.targetX = engine.sealX
                    }
                    engine.stageSize = newSize
                }
                .contentShape(Rectangle())
                .gesture(dragGesture(in: geo.size))
                .overlay(alignment: .top) {
                    hud
                        .allowsHitTesting(false)
                }
                .overlay(alignment: engine.state == .idle ? .bottom : .top) {
                    statusOverlay
                        .allowsHitTesting(false)
                        .padding(engine.state == .idle ? .bottom : .top, 60)
                }
        }
        .ignoresSafeArea()
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 16_000_000)
                engine.update()
            }
        }
    }

    // MARK: - Scene

    private func gameScene(in size: CGSize) -> some View {
        ZStack(alignment: .bottom) {
            backdrop

            ForEach(engine.items) { item in
                Text(symbol(for: item.kind))
                    .font(.system(size: item.size))
                    .rotationEffect(.degrees(item.rotation))
                    .position(x: item.x, y: item.y)
            }

            water
                .frame(height: 130)

            seal(in: size)
        }
    }

    private func seal(in size: CGSize) -> some View {
        Text("🦭")
            .font(.system(size: 56))
            .position(x: engine.sealX, y: size.height - 88)
            .zIndex(2)
    }

    private var backdrop: some View {
        LinearGradient(
            colors: [.blue.opacity(0.55), .cyan.opacity(0.25), .white.opacity(0.8)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
        .overlay(alignment: .topTrailing) {
            Text("🌙")
                .font(.system(size: 34))
                .padding(.trailing, 26)
                .padding(.top, 185)
                .opacity(0.75)
        }
    }

    private var water: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(.white.opacity(0.65))
                .frame(height: 2)

            LinearGradient(
                colors: [.cyan.opacity(0.5), .blue.opacity(0.8)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Input

    private func dragGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                engine.handlePointerDown(
                    at: value.location.x,
                    width: size.width
                )
            }
            .onEnded { _ in
                engine.handlePointerUp()
            }
    }

    // MARK: - Overlays

    @ViewBuilder
    private var statusOverlay: some View {
        if engine.state == .idle || engine.state == .gameOver {
            VStack(spacing: 10) {
                if engine.state == .idle {
                    instructions
                }

                if engine.didWin {
                    winPrompt
                } else {
                    GameOverView(state: engine.state)
                }
            }
        }
    }

    private var instructions: some View {
        Text("HOLD AND DRAG TO MOVE THE SEAL\n⭐ = 3 🐟 · MISSING IS FREE\n3 🧊 = GAME OVER · 100 🐟 = WIN")
            .font(.retroGameBody)
            .foregroundStyle(.primary.opacity(0.75))
            .multilineTextAlignment(.center)
    }

    private var winPrompt: some View {
        VStack(spacing: 8) {
            Text("100 FISH CAUGHT!")
                .font(.retroGaming(size: 36))
                .foregroundStyle(ThemeGradient.accentVertical)

            Text("TAP TO RESTART")
                .font(.retroGameHeadline)
                .foregroundStyle(.primary.opacity(0.6))
        }
        .padding(48)
        .frame(maxWidth: .infinity)
        .glassEffect(.clear, in: Rectangle())
    }

    private var hud: some View {
        VStack(spacing: 4) {
            HStack {
                Text("HI 🐟 \(engine.highScore)")
                Spacer()
                Text("🐟 \(engine.fishCaught)/\(engine.goalFish)")
            }

            HStack(spacing: 8) {
                Text("🧊 \(engine.iceCaught)/3")
                    .font(.retroGameBody)
                    .foregroundStyle(
                        engine.iceCaught >= 2 ? .red : .primary.opacity(0.6)
                    )
            }
        }
        .font(.retroGameTitle)
        .foregroundStyle(.primary.opacity(0.8))
        .padding(.top, engine.state == .gameOver ? 195 : 95)
        .padding(.horizontal)
    }

    private func symbol(for kind: SealCatchItemKind) -> String {
        switch kind {
        case .fish: "🐟"
        case .star: "⭐"
        case .ice: "🧊"
        }
    }
}

#Preview {
    SealCatchView()
}
