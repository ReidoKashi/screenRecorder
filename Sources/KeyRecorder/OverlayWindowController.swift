import AppKit
import SwiftUI

final class OverlayWindowController {
    private let window: NSWindow

    init(screen: NSScreen, model: OverlayModel) {
        let height: CGFloat = 150
        let horizontalInset: CGFloat = 40
        let topInset: CGFloat = 34
        let frame = NSRect(
            x: screen.frame.minX + horizontalInset,
            y: screen.frame.maxY - height - topInset,
            width: screen.frame.width - (horizontalInset * 2),
            height: height
        )

        let rootView = OverlayRootView()
            .environmentObject(model)
        let hostingView = NSHostingView(rootView: rootView)

        window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.contentView = hostingView
    }

    func show() {
        window.orderFrontRegardless()
    }

    func hide() {
        window.orderOut(nil)
    }
}

private struct OverlayRootView: View {
    @EnvironmentObject private var model: OverlayModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if model.badges.isEmpty {
                Spacer()
            } else {
                HStack(spacing: 12) {
                    ForEach(model.badges) { badge in
                        Text(badge.title)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.black.opacity(0.72))
                            )
                    }
                    Spacer(minLength: 0)
                }
                .padding(18)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.clear)
        .animation(.easeInOut(duration: 0.18), value: model.badges)
    }
}
