import AppKit

// Background of the Droplet style: live system glass, so windows behind the bar show through,
// using only the public material: dark clear glass with a 20% black tint.
// Before macOS 26 there is no system glass: a dark fill.
final class DropletSurfaceView: NSView {
    static let cornerRadius: CGFloat = 18

    // Reduce Transparency: an opaque bar instead of the glass.
    var isOpaqueFallback = false {
        didSet { updateFill() }
    }

    private var glass: NSView?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = Self.cornerRadius
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.appearance = NSAppearance(named: .darkAqua)
            glass.cornerRadius = Self.cornerRadius
            if #available(macOS 27.0, *) { glass.effectIsInteractive = false }
            glass.style = .clear
            glass.tintColor = NSColor(calibratedWhite: 0, alpha: 0.20)
            glass.translatesAutoresizingMaskIntoConstraints = false
            addSubview(glass)
            NSLayoutConstraint.activate([
                glass.leadingAnchor.constraint(equalTo: leadingAnchor),
                glass.trailingAnchor.constraint(equalTo: trailingAnchor),
                glass.topAnchor.constraint(equalTo: topAnchor),
                glass.bottomAnchor.constraint(equalTo: bottomAnchor),
            ])
            self.glass = glass
        }
        updateFill()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Purely decorative: clicks on the bar's empty area go to the taskbar, not the glass.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    private func updateFill() {
        glass?.isHidden = isOpaqueFallback
        layer?.backgroundColor = isOpaqueFallback ? NSColor.black.cgColor
            : (glass == nil ? NSColor.black.withAlphaComponent(0.55).cgColor : nil)
    }
}
