import AppKit
import SwiftUI

/// Panneau flottant, au-dessus de tout (y compris une appli en plein écran), sans voler l'activation au jeu.
final class FloatingPanel: NSPanel, NSWindowDelegate {
    init<V: View>(content: V) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 600),
            styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered, defer: false
        )
        title = "TFT Max"
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        minSize = NSSize(width: 320, height: 360)
        isOpaque = false
        backgroundColor = .clear
        delegate = self

        let blur = NSVisualEffectView()
        blur.material = .hudWindow
        blur.blendingMode = .behindWindow
        blur.state = .active
        let host = NSHostingView(rootView: content)
        host.translatesAutoresizingMaskIntoConstraints = false
        blur.addSubview(host)
        NSLayoutConstraint.activate([
            host.leadingAnchor.constraint(equalTo: blur.leadingAnchor),
            host.trailingAnchor.constraint(equalTo: blur.trailingAnchor),
            host.topAnchor.constraint(equalTo: blur.topAnchor),
            host.bottomAnchor.constraint(equalTo: blur.bottomAnchor),
        ])
        contentView = blur

        if !setFrameUsingName("TFTMaxPanel") {
            if let s = NSScreen.main?.visibleFrame {
                setFrameOrigin(NSPoint(x: s.maxX - 400, y: s.maxY - 620))
            }
        }
        setFrameAutosaveName("TFTMaxPanel")
    }

    static let miniSize = NSSize(width: 340, height: 44)
    static let fullMinSize = NSSize(width: 320, height: 360)

    /// Passe du grand panneau à la barre mini (et inversement), en gardant le coin haut-droit en place.
    func setCompact(_ compact: Bool, animate: Bool = true) {
        for b in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            standardWindowButton(b)?.isHidden = compact
        }
        let d = UserDefaults.standard
        let target: NSRect
        if compact {
            if frame.height > Self.miniSize.height + 20 { d.set(NSStringFromRect(frame), forKey: "fullFrame") }
            styleMask.remove(.resizable)
            minSize = Self.miniSize
            target = NSRect(x: frame.maxX - Self.miniSize.width, y: frame.maxY - Self.miniSize.height,
                            width: Self.miniSize.width, height: Self.miniSize.height)
        } else {
            styleMask.insert(.resizable)
            minSize = Self.fullMinSize
            var full = d.string(forKey: "fullFrame").map(NSRectFromString)?.size ?? NSSize(width: 380, height: 600)
            if full.height < Self.fullMinSize.height { full = NSSize(width: 380, height: 600) }
            target = NSRect(x: frame.maxX - full.width, y: frame.maxY - full.height,
                            width: full.width, height: full.height)
        }
        setFrame(target, display: true, animate: animate)
    }

    override var canBecomeKey: Bool { true }

    func show() {
        orderFrontRegardless()
        makeKey()
        NotificationCenter.default.post(name: .tftMaxPanelShown, object: nil)
    }

    // Fermer = cacher ; l'appli reste dans la barre de menus.
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        orderOut(nil)
        return false
    }
}
