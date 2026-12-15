import AppKit
import SwiftUI
import Carbon.HIToolbox

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = Store()
    var panel: FloatingPanel!
    var statusItem: NSStatusItem!
    var hotKeys: [HotKey] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel = FloatingPanel(content: RootView().environment(store))
        store.onCompactChange = { [weak self] in self?.panel.setCompact($0) }
        store.onHide = { [weak self] in self?.panel.orderOut(nil) }
        setUpMenu()
        hotKeys = [
            HotKey(keyCode: kVK_ANSI_T, id: 1) { [weak self] in self?.togglePanel() },   // ⌃⌥T cacher / afficher
            HotKey(keyCode: kVK_ANSI_M, id: 2) { [weak self] in self?.toggleCompact() }, // ⌃⌥M mini / grand
        ]
        store.reload()
        // Nouvelle liste de compos : au lancement, puis toutes les 6 heures.
        Task { [store] in
            while true {
                await store.checkForUpdate()
                try? await Task.sleep(for: .seconds(6 * 3600))
            }
        }
        if store.compact { panel.setCompact(true, animate: false) }
        panel.show()
        if let out = ProcessInfo.processInfo.environment["TFTMAX_SNAPSHOT"] { snapshot(to: out) }
    }

    /// Vérification : enregistre le panneau en PNG puis quitte (TFTMAX_SNAPSHOT=chemin.png).
    func snapshot(to path: String) {
        if let h = ProcessInfo.processInfo.environment["TFTMAX_HEIGHT"].flatMap(Double.init) {
            var f = panel.frame
            f.size = NSSize(width: 380, height: h)
            panel.setFrame(f, display: true)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [self] in
            let v = panel.contentView!
            if let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) {
                v.cacheDisplay(in: v.bounds, to: rep)
                try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
            }
            NSApp.terminate(nil)
        }
    }

    func setUpMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let b = statusItem.button {
            b.image = NSImage(systemSymbolName: "square.grid.3x3.fill", accessibilityDescription: "TFT Max")
            b.toolTip = "TFT Max"
        }
        let menu = NSMenu()
        func add(_ title: String, _ sel: Selector, _ key: String = "") {
            let i = NSMenuItem(title: title, action: sel, keyEquivalent: key)
            i.target = self
            menu.addItem(i)
        }
        add("Afficher / cacher (⌃⌥T)", #selector(togglePanel))
        add("Mode mini / grand (⌃⌥M)", #selector(toggleCompact))
        menu.addItem(.separator())
        add("Recharger les compos", #selector(reload), "r")
        add("Chercher une nouvelle liste de compos", #selector(checkUpdate))
        add("Mettre à jour les données Riot", #selector(refreshRiot))
        add("Ouvrir comps.json", #selector(openComps))
        menu.addItem(.separator())
        let legal = NSMenuItem(title: "Non approuvé ni soutenu par Riot Games", action: nil, keyEquivalent: "")
        legal.isEnabled = false
        menu.addItem(legal)
        menu.addItem(.separator())
        add("Quitter TFT Max", #selector(quit), "q")
        statusItem.menu = menu
    }

    @objc func togglePanel() { panel.isVisible ? panel.orderOut(nil) : panel.show() }
    @objc func toggleCompact() {
        if !panel.isVisible { panel.show() }
        store.compact.toggle()
    }
    @objc func reload() { store.reload() }
    @objc func checkUpdate() { Task { await store.checkForUpdate() } }
    @objc func refreshRiot() { Task { await store.refreshRiot() } }
    @objc func openComps() { NSWorkspace.shared.open(store.compsURL) }
    @objc func quit() { NSApp.terminate(nil) }
}
