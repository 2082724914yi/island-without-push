import ActivityKit
import SwiftUI
import WidgetKit

@main
struct IslandBundle: WidgetBundle {
    var body: some Widget {
        IslandLiveActivity()
    }
}

/// The Dynamic Island and the lock-screen banner. Everything shown comes from the ContentState the
/// App sends (a sprite name and a line); the sprites are compiled in from Shared/PixelArt.swift.
struct IslandLiveActivity: Widget {
    /// The compact island shows the compact grid at 1 pt per art pixel.
    static let compactScale: CGFloat = 1
    /// Expanded island and lock screen: the wide grid at 2 pt per art pixel.
    static let wideScale: CGFloat = 2
    /// The minimal island (another app's activity sits beside ours, so each gets a small circle)
    /// shows a window around the sprite's middle.
    /// The right-hand furniture of her scene, shown beside the sprite on the compact island.
    static let furnitureCrop = PixelCrop(x: 75, y: 20, w: 22, h: 27)

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            LockScreenBanner(state: context.state, stale: context.isStale)
                .activityBackgroundTint(Color.black.opacity(0.78))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let state = context.state
            let stale = context.isStale
            let sprite = SpriteState(name: state.state)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    SpriteView(state: sprite, wide: true, scale: IslandLiveActivity.wideScale, gray: stale)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(stale ? IslandWords.stale : state.line)
                        .font(.subheadline).lineLimit(1)
                        .foregroundStyle(stale ? HierarchicalShapeStyle.secondary : HierarchicalShapeStyle.primary)
                        .frame(maxWidth: .infinity)
                }
            } compactLeading: {
                SpriteView(state: sprite, scale: IslandLiveActivity.compactScale, gray: stale).padding(.leading, 2)
            } compactTrailing: {
                SpriteView(state: sprite, wide: true, scale: 1, gray: stale, crop: IslandLiveActivity.furnitureCrop)
                    .padding(.trailing, 2)
            } minimal: {
                SpriteView(state: sprite, scale: 2.0 / 3.0, gray: stale)
            }
        }
    }
}

struct LockScreenBanner: View {
    let state: IslandAttributes.ContentState
    let stale: Bool

    var body: some View {
        VStack(spacing: 8) {
            SpriteView(state: SpriteState(name: state.state), wide: true, scale: IslandLiveActivity.wideScale, gray: stale)
            Text(stale ? IslandWords.stale : state.line)
                .font(.subheadline).lineLimit(1)
                .foregroundStyle(stale ? Color.white.opacity(0.6) : Color.white)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .overlay(alignment: .topTrailing) { tuck }
    }

    /// 收起: ends the card and the island until she next opens the App and leaves it (iOS 17+).
    @ViewBuilder private var tuck: some View {
        if #available(iOS 17.0, *) {
            Button(intent: TuckIslandIntent()) {
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .padding(4)
        }
    }
}
