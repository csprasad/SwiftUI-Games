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
                        .padding(.top, 120)
                }
                .overlay {
                    statusOverlay
                        .allowsHitTesting(false)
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
                .padding(.top, 215)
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
        switch engine.state {
        case .idle:
            GameStartView(
                title: "SEAL CATCH",
                instructions: "HOLD AND DRAG TO MOVE THE SEAL",
                rules: [
                    "⭐ = 3 🐟",
                    "MISSING IS FREE",
                    "3 🧊 = GAME OVER",
                    "100 🐟 = WIN"
                ],
                highScore: engine.highScore
            )

        case .gameOver:
            ZStack {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()

                GameOverView(
                    state: .gameOver,
                    score: engine.fishCaught,
                    highScore: engine.highScore
                )
            }

        case .won:
            ZStack {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()

                GameWinView(
                    title: "SEAL-EBRATION TIME!",
                    score: engine.fishCaught,
                    highScore: engine.highScore,
                    message: "SEAL'S TUMMY SAYS ENOUGH!",
                    buttonText: "TAP TO FEED ANOTHER SEAL"
                )
            }

        case .playing, .paused:
            EmptyView()
        }
    }
    
    private var hud: some View {
        HStack {
            hudItem("HI", value: "\(engine.highScore)", color: .orange)

            Spacer()

            hudItem(
                symbol(for: .fish),
                value: "\(engine.fishCaught)/\(engine.goalFish)",
                color: .green
            )

            Spacer()

            hudItem(
                symbol(for: .ice),
                value: "\(engine.iceCaught)/3",
                color: engine.iceCaught >= 2 ? .red : .primary
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    private func hudItem(_ title: String, value: String, color: Color) -> some View {
        HStack(spacing: 3) {
            Text(title)
                .font(.retroGameHeadline)
                .foregroundStyle(.primary)
            
            Text(value)
                .font(.retroGameHeadline)
                .foregroundStyle(color)
        }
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
