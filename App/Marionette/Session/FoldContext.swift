// Copyright © 2026 Turing Software, LLC
// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI
import MarionetteKit

/// How the device is folded, as far as layout is concerned.
///
/// This file and `SessionArrangement.swift` are the only places that use iPhone Duo API; everything
/// in them is behind `#available(iOS 27.1, *)`. The pose comes from the system's *division* reserved
/// region — where it says content should split — never from the hinge angle.
struct FoldContext: Hashable {
    typealias Pose = SessionFoldPose

    var pose: Pose = .standard
    /// The fold's frame in the arrangement's coordinate space, when there is one.
    var division: CGRect?
    /// True when a test argument, not the system, produced this context.
    var isSimulated = false

    var separatesPanes: Bool { pose.separatesPanes }

    /// Page sizes in the same coordinate space as the reported hinge. The reading direction
    /// decides which physical page is leading, including when the hinge is off centre.
    func panes(in size: CGSize, direction: LayoutDirection) -> (stage: CGSize, deck: CGSize) {
        guard let division else { return (size, size) }
        switch pose {
        case .standard, .fullyOpen:
            return (size, size)
        case .book:
            let left = CGSize(width: max(0, min(size.width, division.minX)), height: size.height)
            let right = CGSize(width: max(0, size.width - max(0, division.maxX)), height: size.height)
            return direction == .leftToRight ? (left, right) : (right, left)
        case .docked:
            let upper = CGSize(width: size.width, height: max(0, min(size.height, division.minY)))
            let lower = CGSize(width: size.width, height: max(0, size.height - max(0, division.maxY)))
            return (upper, lower)
        }
    }

    /// Insets against the hinge belong to the space between panes.
    func stageInsets(_ insets: EdgeInsets) -> EdgeInsets {
        var result = insets
        if pose == .docked { result.bottom = 0 }
        if pose == .book { result.trailing = 0 }
        return result
    }

    /// Reads the fold from the system for a view's geometry.
    @MainActor
    static func resolve(_ proxy: GeometryProxy) -> FoldContext {
        if #available(iOS 27.1, *) {
            let regions = proxy.reservedRegions(kind: .division, options: .includeInactive, layoutDirectionBehavior: .fixed)
            guard let fold = regions.first(where: \.isActive) else {
                return FoldContext(pose: regions.isEmpty ? .standard : .fullyOpen)
            }
            return FoldContext(pose: fold.frame.width >= fold.frame.height ? .docked : .book, division: fold.frame)
        }
        return FoldContext()
    }

    /// The context a `-MarionetteFoldOverride` argument stands for, in a container of the given size.
    static func simulated(_ override: FoldOverride, in size: CGSize) -> FoldContext {
        let thickness = 12.0
        switch override {
        case .fullyOpen:
            return FoldContext(pose: .fullyOpen, isSimulated: true)
        case .docked:
            return FoldContext(pose: .docked, division: CGRect(x: 0, y: (size.height - thickness) / 2, width: size.width, height: thickness), isSimulated: true)
        case .book:
            return FoldContext(pose: .book, division: CGRect(x: (size.width - thickness) / 2, y: 0, width: thickness, height: size.height), isSimulated: true)
        }
    }
}

extension EnvironmentValues {
    @Entry var foldContext = FoldContext()
}

/// Tells its content which side the system stands its bars up along, when it does: on the outer
/// display of a closed iPhone Duo the title bar becomes a column on the trailing side. `nil`
/// everywhere bars are horizontal, and on systems without the notion.
struct VerticalBarEdgeReader<Content: View>: View {
    @ViewBuilder var content: (HorizontalEdge?) -> Content

    var body: some View {
        if #available(iOS 27.1, *) {
            Reader(content: content)
        } else {
            content(nil)
        }
    }

    @available(iOS 27.1, *)
    private struct Reader<Inner: View>: View {
        @Environment(\.toolbarVerticalEdge) private var edge
        @ViewBuilder var content: (HorizontalEdge?) -> Inner

        var body: some View { content(edge) }
    }
}
