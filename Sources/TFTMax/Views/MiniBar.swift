import SwiftUI
import TFTMaxCore

/// Barre mini pendant la partie : la compo suivie, son carry et ses 3 objets. Rien d'autre.
struct MiniBar: View {
    @Environment(Store.self) var store

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            if let comp = store.pinned {
                TierBadge(tier: comp.tier, size: 20)
                if let carry = comp.itemizedUnits.first(where: \.carry) ?? comp.itemizedUnits.first {
                    ChampionIcon(id: carry.champion, size: 28, carry: carry.carry)
                    HStack(spacing: 3) {
                        ForEach(Array(carry.items.enumerated()), id: \.offset) { _, item in
                            ItemIcon(id: item, size: 22)
                        }
                    }
                }
                Text(comp.name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.secondaryText)
                    .lineLimit(1)
                    .truncationMode(.tail)
            } else {
                Image(systemName: "square.grid.3x3.fill").foregroundStyle(Theme.secondaryText)
                Text("TFT Max · ouvre une compo pour la suivre ici")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if let comp = store.pinned, store.teamCode(for: comp) != nil {
                PanelButton(symbol: store.toast == nil ? "doc.on.doc" : "checkmark", help: "Copier pour TFT") { store.copy(comp) }
            }
            PanelButton(symbol: "arrow.up.left.and.arrow.down.right", help: "Agrandir (⌃⌥M)") { store.compact = false }
            PanelButton(symbol: "eye.slash", help: "Cacher (⌃⌥T pour revenir)") { store.onHide?() }
        }
        .padding(.horizontal, Theme.Space.s)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.veil)
        .ignoresSafeArea() // occupe aussi la zone de la barre de titre (boutons cachés)
        .preferredColorScheme(.dark)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { store.compact = false }
    }
}

/// Petit bouton d'icône pour l'en-tête et la barre mini.
struct PanelButton: View {
    let symbol: String
    let help: String
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(hover ? .white : Theme.secondaryText)
                .frame(width: 24, height: 24)
                .background(hover ? Theme.surfaceHover : .clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help(help)
        .accessibilityLabel(help)
    }
}
