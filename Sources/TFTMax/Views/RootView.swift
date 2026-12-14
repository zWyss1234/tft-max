import SwiftUI
import TFTMaxCore

struct RootView: View {
    @Environment(Store.self) var store
    @State private var tab = 0
    @State private var path: [Comp] = []

    var body: some View {
        if store.compact { MiniBar() } else { full }
    }

    var full: some View {
        VStack(spacing: 0) {
            header
            Picker("Onglet", selection: $tab) {
                Text("Compos").tag(0)
                Text("Bases").tag(1)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, Theme.Space.m)
            .padding(.bottom, Theme.Space.s)

            if let e = store.error { banner(e, symbol: "exclamationmark.triangle.fill", color: .orange) }
            if let i = store.info { banner(i, symbol: "info.circle", color: Theme.secondaryText) }

            Group {
                if tab == 0 {
                    NavigationStack(path: $path) {
                        CompListView()
                            .navigationDestination(for: Comp.self) { CompDetailView(comp: $0) }
                    }
                } else {
                    BasicsView()
                }
            }
            .frame(maxHeight: .infinity)
        }
        .overlay(alignment: .bottom) {
            if let t = store.toast { ToastView(text: t).padding(.bottom, Theme.Space.m).padding(.horizontal, Theme.Space.m) }
        }
        .animation(.spring(duration: 0.3, bounce: 0.15), value: store.toast)
        .background(Theme.veil)
        .frame(minWidth: 320, minHeight: 360)
        .preferredColorScheme(.dark)
        .task(id: store.file?.comps.count) {
            let env = ProcessInfo.processInfo.environment
            if env["TFTMAX_TAB"] == "bases" { tab = 1 }
            if let id = env["TFTMAX_OPEN"], let c = store.file?.comps.first(where: { $0.id == id }) { path = [c] }
        }
    }

    /// En-tête dans la barre de titre, à droite des boutons de la fenêtre.
    var header: some View {
        HStack(spacing: Theme.Space.s) {
            Text("TFT Max")
                .font(.system(size: 13, weight: .bold))
            Spacer(minLength: Theme.Space.s)
            if let f = store.file {
                Text("Set \(f.set) · \(f.patch)")
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Theme.secondaryText)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Theme.surface, in: Capsule())
                    .help("Compos mises à jour le \(Self.frenchDate(f.updated))")
            }
            PanelButton(symbol: "arrow.down.right.and.arrow.up.left", help: "Mode mini (⌃⌥M)") { store.compact = true }
            PanelButton(symbol: "eye.slash", help: "Cacher (⌃⌥T pour revenir)") { store.onHide?() }
        }
        .padding(.leading, 76) // laisse la place aux boutons rouge / jaune / vert
        .padding(.trailing, Theme.Space.s)
        .frame(height: 28)
        .padding(.top, 2)
        .padding(.bottom, Theme.Space.s)
    }

    func banner(_ text: String, symbol: String, color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: symbol).foregroundStyle(color)
            Text(text).foregroundStyle(.white.opacity(0.85)).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .font(.system(size: 11))
        .padding(Theme.Space.s)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .padding(.horizontal, Theme.Space.m)
        .padding(.bottom, Theme.Space.s)
    }

    static func frenchDate(_ iso: String) -> String {
        let p = iso.split(separator: "-")
        return p.count == 3 ? "\(p[2])/\(p[1])/\(p[0])" : iso
    }
}
