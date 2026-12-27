//
//  ArcadeCard.swift
//  Monorepo
//
/// Created by `C S Prasad` on `01/02/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct ArcadeGameRow: View {
    let game: GameRoute
    let index: Int

    var body: some View {
        HStack(spacing: 12) {
            Text(String(format: "%02d", index))
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(.tertiary)
                .frame(width: 22, alignment: .leading)

            VStack(alignment: .leading, spacing: 5) {
                Text(game.info.title.uppercased())
                    .font(.retroGaming(size: 16))
                    .tracking(0.3)
                    .foregroundStyle(game.info.isAvailable ? ThemeGradient.accentVertical.opacity(1) : ThemeGradient.accentVertical.opacity(0.4))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(game.info.note)
                    .font(.retroGaming(size: 9))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            if game.info.isAvailable {
                Text("PLAY")
                    .font(.retroGaming(size: 8))
                    .tracking(0.6)
                    .foregroundStyle(Color.orange)
            } else {
                Text("SOON")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.4)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 15)
        .contentShape(Rectangle())
        .opacity(game.info.isAvailable ? 1 : 0.48)
    }
}
