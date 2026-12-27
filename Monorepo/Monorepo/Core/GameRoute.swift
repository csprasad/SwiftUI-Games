//
//  GameRoute.swift
//  Monorepo
//
/// Created by `C S Prasad` on `30/01/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct GameInfo {
    var title: String
    var note: String
    var icon: String
    var isAvailable: Bool = true
}

enum GameRoute: Hashable, Identifiable, CaseIterable {
    case commitSnake
    case dinoRun
    case flappyBird
    case orbitDodge
    case sealCatch
    case simon
    case comingSoon

    var id: Self { self }

    var info: GameInfo {
        switch self {
        case .commitSnake:
            GameInfo(title: "Commit Snake",
                    note: "Grow your green streak, eat the cherry.",
                    icon: "point.topleft.down.curvedto.point.bottomright.up",
                    isAvailable: true)
        case .dinoRun:
            GameInfo(title: "Dino Run",
                     note: "Classic Chrome offline game.",
                     icon: "figure.gymnastics",
                     isAvailable: true)
        case .flappyBird:
            GameInfo(title: "Flappy Bird",
                     note: "Tap to flap, dodge the pipes.",
                     icon: "bird.fill",
                     isAvailable: true)
        case .orbitDodge:
            GameInfo(title: "Orbit Dodge",
                     note: "Dodge incoming comets. Tap to reverse orbit.",
                     icon: "moonphase.full.moon",
                     isAvailable: true)
        case .sealCatch:
            GameInfo(title: "Seal Catch",
                     note: "Catch fish, dodge ice.",
                     icon: "fish.fill",
                     isAvailable: true)
        case .simon:
            GameInfo(
                title: "Simon",
                note: "Test your memory",
                icon: "square.grid.2x2.fill",
                isAvailable: true
            )
        case .comingSoon:
            GameInfo(title: "Mini Game",
                    note: "Coming soon...",
                    icon: "gamecontroller",
                    isAvailable: false)
        }
    }

    /// Produces the destination view for this game route and configures navigation UI.
    /// - Returns: A view presenting the route's destination with an inline navigation bar title and a centered toolbar title using the route's `info.title` styled with `.retroGameTitle3` and `ThemeGradient.accentVertical`.
    @ViewBuilder
    func destination() -> some View {
        destinationView()
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    GameBackButton()
                }

                ToolbarItem(placement: .principal) {
                    Text(info.title)
                        .font(.retroGameTitle2)
                        .foregroundStyle(ThemeGradient.accentVertical)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)

    }

    /// Provide the destination view for this route.
    /// 
    /// Maps each `GameRoute` case to the corresponding game view; unavailable routes present a "Coming Soon!" placeholder.
    /// - Returns: A view to present for the route (the game view for available routes or a "Coming Soon!" text for unavailable routes).
    @ViewBuilder
    private func destinationView() -> some View {
        switch self {
        case .commitSnake:
            CommitSnakeGame()
        case .dinoRun:
            DinoRunView()
        case .flappyBird:
            FlappyBird()
        case .orbitDodge:
            OrbitDodge()
        case .sealCatch:
            SealCatchView()
        case .simon:
            SimonView()
        case .comingSoon:
            Text("Coming Soon!")
        }
    }
}


struct GameBackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Text("<")
                .font(.retroGameHeadline)
                .foregroundStyle(.primary)
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Back to games")
    }
}
