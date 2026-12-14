import SwiftUI
import TFTMaxCore

enum CostColor {
    static func color(_ cost: Int?) -> Color {
        switch cost {
        case 1: .gray
        case 2: .green
        case 3: .blue
        case 4: .purple
        case 5: .yellow
        default: .secondary
        }
    }
}

struct ChampionIcon: View {
    @Environment(Store.self) var store
    let id: String
    var size: CGFloat = 32

    var body: some View {
        let cost = store.catalog.championCost(id)
        ZStack {
            if let img = store.image(store.catalog.championIconURL(id, version: store.version)) {
                Image(nsImage: img).resizable().scaledToFill()
            } else {
                Color.black.opacity(0.4)
                Text(String(store.catalog.championName(id).prefix(2)))
                    .font(.system(size: size * 0.35, weight: .bold))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.18))
        .overlay(RoundedRectangle(cornerRadius: size * 0.18).stroke(CostColor.color(cost), lineWidth: 2))
        .help("\(store.catalog.championName(id))\(cost.map { " · \($0) PO" } ?? "")")
    }
}

struct ItemIcon: View {
    @Environment(Store.self) var store
    let id: String
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            if let img = store.image(store.catalog.itemIconURL(id, version: store.version)) {
                Image(nsImage: img).resizable().scaledToFit()
            } else {
                Color.black.opacity(0.4)
                Image(systemName: "shippingbox").font(.system(size: size * 0.45))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .help(store.catalog.itemName(id))
    }
}

struct TierBadge: View {
    let tier: Tier
    var body: some View {
        Text(tier.rawValue)
            .font(.system(size: 12, weight: .heavy))
            .frame(width: 22, height: 22)
            .background(color, in: RoundedRectangle(cornerRadius: 5))
            .foregroundStyle(.black)
    }
    var color: Color {
        switch tier {
        case .S: Color(red: 1, green: 0.42, blue: 0.42)
        case .A: Color(red: 1, green: 0.72, blue: 0.35)
        case .B: Color(red: 1, green: 0.9, blue: 0.45)
        case .C: Color(red: 0.6, green: 0.9, blue: 0.5)
        }
    }
}
