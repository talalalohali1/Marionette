// Copyright © 2026 Turing Software, LLC
// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI
import MarionetteKit

/// A single display surface and input responder stay mounted as the fold changes. In book pose
/// the desktop takes the leading page. In laptop pose it takes the upper pane. Flat, the input
/// deck overlays the desktop.
struct SessionArrangement<Stage: View, Deck: View>: View {
    var foldOverride: FoldOverride?
    var onPoseChange: (FoldContext.Pose) -> Void = { _ in }
    @ViewBuilder var stage: Stage
    @ViewBuilder var deck: Deck
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        GeometryReader { proxy in
            let fold = foldOverride.map { FoldContext.simulated($0, in: proxy.size) } ?? FoldContext.resolve(proxy)
            let panes = fold.panes(in: proxy.size, direction: layoutDirection)
            ZStack {
                stage
                    .frame(width: panes.stage.width, height: panes.stage.height)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                deck
                    .frame(width: panes.deck.width, height: panes.deck.height)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
            .environment(\.foldContext, fold)
            .background(Color.black)
            .onChange(of: fold.pose, initial: true) { _, pose in onPoseChange(pose) }
            .overlay(alignment: .top) {
                if fold.isSimulated {
                    Text("Simulated fold")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.yellow, in: .capsule)
                        .foregroundStyle(.black)
                        .padding(.top, 4)
                        .allowsHitTesting(false)
                        .accessibilityIdentifier("simulated-fold-label")
                }
            }
        }
        // The hinge belongs to the window. A keyboard notification cannot move it.
        .ignoresSafeArea(.keyboard)
    }
}
