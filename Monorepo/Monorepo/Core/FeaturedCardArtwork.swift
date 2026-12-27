//
//
//  ArcadePalette.swift
//  Monorepo
//
/// Created by `C S Prasad` on `27/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct FeaturedCardArtwork: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.12), lineWidth: 1)
                    .frame(width: 190, height: 190)

                Circle()
                    .stroke(Color.orange.opacity(0.10), lineWidth: 1)
                    .frame(width: 135, height: 135)

                Circle()
                    .fill(Color.orange.opacity(0.07))
                    .frame(width: 84, height: 84)

                Text("*")
                    .font(.system(size: 76, weight: .black))
                    .foregroundStyle(Color.orange.opacity(0.12))
                    .rotationEffect(.degrees(-15))
            }
            .position(x: proxy.size.width - 38, y: proxy.size.height - 30)
        }
        .allowsHitTesting(false)
    }
}

