import AppKit
import SwiftUI

// Background of the Droplet style: live system glass, so windows behind the bar show through.
// The glass is masked to 66% in the centre and full strength along a soft 7 pt rim (the
// water-drop refraction), dimmed 44%, with a hairline fading from white (top) to black (bottom).
// SwiftUI is used only here: NSGlassEffectView ignores layer masks, and the masked glass
// needs SwiftUI's .glassEffect + .mask. Before macOS 26 there is no system glass: dark fill.
final class DropletSurfaceView: NSView {
    static let cornerRadius: CGFloat = 18

    // Reduce Transparency: an opaque bar instead of the glass.
    var isOpaqueFallback = false {
        didSet { updateFill() }
    }

    private var host: NSView?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = Self.cornerRadius
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        if #available(macOS 26.0, *) {
            let glass = GlassHost(rootView: DropletGlass())
            glass.translatesAutoresizingMaskIntoConstraints = false
            addSubview(glass)
            NSLayoutConstraint.activate([
                glass.leadingAnchor.constraint(equalTo: leadingAnchor),
                glass.trailingAnchor.constraint(equalTo: trailingAnchor),
                glass.topAnchor.constraint(equalTo: topAnchor),
                glass.bottomAnchor.constraint(equalTo: bottomAnchor),
            ])
            host = glass
        }
        updateFill()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateFill() {
        host?.isHidden = isOpaqueFallback
        layer?.backgroundColor = isOpaqueFallback ? NSColor.black.cgColor
            : (host == nil ? NSColor.black.withAlphaComponent(0.55).cgColor : nil)
    }

    @available(macOS 26.0, *)
    final class GlassHost: NSHostingView<DropletGlass> {
        // Purely decorative: clicks on the bar's empty area go to the taskbar, not the glass.
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}

@available(macOS 26.0, *)
struct DropletGlass: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: DropletSurfaceView.cornerRadius, style: .continuous)
        shape
            .fill(.clear)
            .glassEffect(.clear, in: shape)
            .mask {
                shape.fill(.black.opacity(0.66))
                    .overlay(shape.strokeBorder(.black, lineWidth: 7).blur(radius: 2))
            }
            .overlay(shape.fill(.black.opacity(0.44)))
            .overlay {
                shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.34), .clear, .black.opacity(0.45)],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 0.7)
            }
    }
}
