//
//
//  SimonPadView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `27/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct SimonPadView: View {

    let index: Int
    let color: Color
    let activeColor: Color
    let isActive: Bool
    let isEnabled: Bool
    let action: () -> Void

    @State private var isTapped = false
    @State private var highlightTask: Task<Void, Never>?

    private var isHighlighted: Bool {
        isActive || isTapped
    }

    var body: some View {
        Button {
            showTapHighlight()
            action()
        } label: {
            padShape
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel("Colour \(index + 1)")
        .onDisappear {
            highlightTask?.cancel()
            highlightTask = nil
            isTapped = false
        }
    }

    private var padShape: some View {
        RoundedRectangle(cornerRadius: 26, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [color.opacity(0.95), color],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                activeColor.opacity(0.95),
                                activeColor.opacity(0.35),
                                .clear
                            ],
                            center: .center,
                            startRadius: 5,
                            endRadius: 190
                        )
                    )
                    .opacity(isHighlighted ? 1 : 0)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(
                        .white.opacity(isHighlighted ? 0.65 : 0.20),
                        lineWidth: isHighlighted ? 2.5 : 1.5
                    )
            }
            .shadow(
                color: color.opacity(isHighlighted ? 0.65 : 0.20),
                radius: isHighlighted ? 22 : 7,
                y: isHighlighted ? 4 : 6
            )
            .scaleEffect(isHighlighted ? 0.97 : 1)
            .animation(.easeOut(duration: 0.16), value: isHighlighted)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(RoundedRectangle(cornerRadius: 26))
    }

    private func showTapHighlight() {
        highlightTask?.cancel()
        isTapped = true

        highlightTask = Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: 150_000_000)
            } catch {
                return
            }

            isTapped = false
            highlightTask = nil
        }
    }
}
