import SwiftUI
import TFTMaxCore

/// Bouton « Copier pour TFT » : code du planificateur d'équipe, à coller dans le jeu
/// pour surligner les champions dans le shop.
struct CopyToGameButton: View {
    @Environment(Store.self) var store
    let comp: Comp
    @State private var hover = false

    var body: some View {
        let enabled = store.teamCode(for: comp) != nil
        Button { store.copy(comp) } label: {
            HStack(spacing: 5) {
                Image(systemName: "doc.on.doc.fill").font(.system(size: 10, weight: .bold))
                Text("Copier pour TFT").font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(enabled ? .black.opacity(0.85) : Theme.tertiaryText)
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(
                enabled ? AnyShapeStyle(Theme.carry.opacity(hover ? 1 : 0.9)) : AnyShapeStyle(Theme.surface),
                in: Capsule()
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .onHover { hover = $0 }
        .keyboardShortcut("c", modifiers: [.command, .shift])
        .help(enabled
              ? "Copie le code du planificateur d'équipe (⇧⌘C). Colle-le dans TFT : les champions seront surlignés dans ton shop."
              : "Il manque encore le code du planificateur d’un champion de cette compo.")
    }
}

/// Bandeau de confirmation en bas du panneau.
struct ToastView: View {
    let text: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            Text(text).lineLimit(2)
        }
        .font(.system(size: 11, weight: .semibold))
        .padding(.horizontal, Theme.Space.m)
        .padding(.vertical, Theme.Space.s)
        .background(.black.opacity(0.85), in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 10, y: 4)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
