import SwiftUI
import TFTMaxCore

struct ChampionIcon: View {
    @Environment(Store.self) var store
    let id: String
    var size: CGFloat = 32
    var carry = false
    var round = false

    var body: some View {
        let cost = store.catalog.championCost(id)
        let shape = RoundedRectangle(cornerRadius: round ? size / 2 : size * 0.2, style: round ? .circular : .continuous)
        ZStack {
            if let img = store.image(store.catalog.championIconURL(id, version: store.version)) {
                Image(nsImage: img).resizable().scaledToFill()
            } else {
                Theme.surface
                Text(String(store.catalog.championName(id).prefix(2)))
                    .font(.system(size: size * 0.34, weight: .semibold))
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Theme.cost(cost), lineWidth: max(1.5, size * 0.06)))
        .overlay(alignment: .topTrailing) {
            if carry { CarryStar(size: max(10, size * 0.36)).offset(x: size * 0.12, y: -size * 0.12) }
        }
        .help("\(store.catalog.championName(id))\(cost.map { " · \($0) PO" } ?? "")\(carry ? " · carry" : "")")
        .accessibilityLabel(store.catalog.championName(id))
    }
}

struct CarryStar: View {
    var size: CGFloat = 12
    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size * 0.6, weight: .bold))
            .foregroundStyle(.black.opacity(0.85))
            .frame(width: size, height: size)
            .background(Theme.carry, in: Circle())
            .overlay(Circle().strokeBorder(.black.opacity(0.35), lineWidth: 0.5))
    }
}

struct ItemIcon: View {
    @Environment(Store.self) var store
    let id: String
    var size: CGFloat = 24

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
        ZStack {
            if let img = store.image(store.catalog.itemIconURL(id, version: store.version)) {
                Image(nsImage: img).resizable().scaledToFit()
            } else {
                Theme.surface
                Image(systemName: "shippingbox").font(.system(size: size * 0.42)).foregroundStyle(Theme.tertiaryText)
            }
        }
        .frame(width: size, height: size)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.14), lineWidth: 0.5))
        .help(store.catalog.itemName(id))
        .accessibilityLabel(store.catalog.itemName(id))
    }
}

struct TierBadge: View {
    let tier: Tier
    var size: CGFloat = 22
    var body: some View {
        Text(tier.rawValue)
            .font(.system(size: size * 0.55, weight: .heavy, design: .rounded))
            .frame(width: size, height: size)
            .background(Theme.tier(tier), in: RoundedRectangle(cornerRadius: size * 0.27, style: .continuous))
            .foregroundStyle(.black.opacity(0.82))
            .accessibilityLabel("Tier \(tier.rawValue)")
    }
}

/// Étiquette du style de jeu (niveau 8 rapide, reroll…).
struct StyleTag: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Theme.secondaryText)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(Theme.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 0.5))
    }
}
