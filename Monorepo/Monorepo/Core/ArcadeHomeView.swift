//
//  ArcadeHomeView.swift
//  Monorepo
//
/// Created by `C S Prasad` on `30/01/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct ArcadeHomeView: View {
    private let games = GameRoute.allCases
    private let featuredGame: GameRoute = .sealCatch
    private let accent = Color.orange

    private var availableGameCount: Int {
        games.filter { $0.info.isAvailable }.count
    }

    private var remainingGames: [GameRoute] {
        games.filter { $0 != featuredGame }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemBackground)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        masthead
                        featuredSection
                        gameSection
                        footer
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 26)
                    .padding(.bottom, 36)
                }
                .navigationDestination(for: GameRoute.self) { route in
                    route.destination()
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
        .tint(accent)
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 15) {
            VStack(alignment: .leading, spacing: 5) {
                Text("SWIFTUI")
                    .font(.retroGameLargeTitle)
                    .tracking(2)
                    .foregroundStyle(ThemeGradient.accentVertical)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("ARCADE CLUB")
                    .font(.retroGaming(size: 11))
                    .tracking(2.2)
                    .foregroundStyle(.primary)
            }

            HStack(spacing: 10) {
                Rectangle()
                    .fill(ThemeGradient.accentHorizontal)
                    .frame(height: 2)

                Text("A COLLECTION OF MINI GAMES")
                    .font(.retroGaming(size: 8))
                    .tracking(1)
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }

            HStack(spacing: 8) {
                Circle()
                    .fill(accent)
                    .frame(width: 6, height: 6)

                Text("\(availableGameCount) GAMES AVAILABLE")
                    .font(.retroGaming(size: 9))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var featuredSection: some View {
        NavigationLink(value: featuredGame) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("NEW ON THE MENU")
                        .font(.retroGaming(size: 9))
                        .tracking(1.5)
                        .foregroundStyle(accent)

                    Spacer()

                    Text("01 / \(String(format: "%02d", availableGameCount))")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 24)

                Text(featuredGame.info.title.uppercased())
                    .font(.retroGameTitle)
                    .tracking(0.6)
                    .foregroundStyle(ThemeGradient.accentHorizontal)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                Text(featuredGame.info.note)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.top, 7)

                Spacer(minLength: 22)

                HStack {
                    Text("PLAY NOW")
                        .font(.retroGameBody)
                        .tracking(1.2)
                        .foregroundStyle(.orange)

                    Spacer()

                    Text(">")
                        .font(.retroGameTitle3)
                        .foregroundStyle(.orange)
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 13)
                .glassEffect(.regular.tint(.orange.opacity(0.1)), in: .rect(cornerRadius: 8))

            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 218, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(.regularMaterial)
                    .overlay(alignment: .bottomTrailing) {
                        FeaturedCardArtwork()
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(accent.opacity(0.35), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var gameSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .firstTextBaseline) {
                Text("ALL GAMES")
                    .font(.retroGameTitle3)
                    .foregroundStyle(.primary)

                Spacer()

                Text("\(remainingGames.filter { $0.info.isAvailable }.count) MORE")
                    .font(.retroGaming(size: 9))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 0) {
                ForEach(Array(remainingGames.enumerated()), id: \.element.id) { index, game in
                    NavigationLink(value: game) {
                        ArcadeGameRow(game: game, index: index + 2)
                    }
                    .buttonStyle(.plain)
                    .disabled(!game.info.isAvailable)

                    if index < remainingGames.count - 1 {
                        Rectangle()
                            .fill(.primary.opacity(0.09))
                            .frame(height: 1)
                    }
                }
            }
            .padding(.horizontal, 16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 13))
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(.primary.opacity(0.10), lineWidth: 1)
            }
        }
    }

    private var footer: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("GOOD LUCK, PLAYER.")
                    .font(.retroGaming(size: 9))
                    .tracking(1.1)
                    .foregroundStyle(.primary)

                Text("MADE FOR THE LOVE OF PLAY.")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("#")
                .font(.system(size: 23, weight: .black))
                .foregroundStyle(accent)
                .rotationEffect(.degrees(-12))
        }
        .padding(.top, 1)
    }
}


#Preview {
    ArcadeHomeView()
}
