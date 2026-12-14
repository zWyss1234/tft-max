import SwiftUI
import TFTMaxCore

struct CompDetailView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) private var dismiss
    let comp: Comp

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Button { dismiss() } label: {
                    Label("Compos", systemImage: "chevron.left").font(.caption.weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .keyboardShortcut(.escape, modifiers: [])

                HStack(spacing: 8) {
                    TierBadge(tier: comp.tier)
                    Text(comp.name).font(.title3.weight(.bold))
                }

                section("Itémisation") {
                    ForEach(comp.itemizedUnits, id: \.champion) { u in
                        HStack(spacing: 8) {
                            ChampionIcon(id: u.champion, size: 34)
                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 4) {
                                    Text(store.catalog.championName(u.champion)).font(.subheadline.weight(.semibold))
                                    if u.carry {
                                        Text("CARRY").font(.system(size: 9, weight: .heavy))
                                            .padding(.horizontal, 4).padding(.vertical, 1)
                                            .background(.yellow.opacity(0.85), in: Capsule())
                                            .foregroundStyle(.black)
                                    }
                                }
                                ForEach(Array(u.items.enumerated()), id: \.offset) { _, item in
                                    HStack(spacing: 6) {
                                        ItemIcon(id: item, size: 20)
                                        Text(store.catalog.itemName(item)).font(.caption)
                                    }
                                }
                            }
                        }
                    }
                }

                section("Placement") { BoardView(units: comp.units) }

                section("Plan de jeu · \(comp.style)") {
                    ForEach(comp.levels, id: \.self) { l in
                        Label(l, systemImage: "arrow.up.circle").font(.caption)
                    }
                }

                section("Équipe finale") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 6)], alignment: .leading, spacing: 6) {
                        ForEach(comp.units, id: \.champion) { u in
                            VStack(spacing: 2) {
                                ChampionIcon(id: u.champion, size: 34)
                                Text(store.catalog.championName(u.champion)).font(.caption2).lineLimit(1)
                                if let c = store.catalog.championCost(u.champion) {
                                    Text("\(c) PO").font(.system(size: 9)).foregroundStyle(CostColor.color(c))
                                }
                            }
                        }
                    }
                }

                if !comp.augments.isEmpty {
                    section("Augments conseillés") {
                        ForEach(comp.augments, id: \.self) { Text("• \($0)").font(.caption) }
                    }
                }

                if !comp.note.isEmpty {
                    Text(comp.note).font(.caption2).foregroundStyle(.secondary)
                }
            }
            .padding(12)
        }
        .navigationTitle(comp.name)
    }

    @ViewBuilder
    func section<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
            content()
        }
    }
}
