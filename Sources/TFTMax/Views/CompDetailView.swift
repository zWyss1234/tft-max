import SwiftUI
import TFTMaxCore

struct CompDetailView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) private var dismiss
    let comp: Comp

    var body: some View {
        VStack(spacing: 0) {
            header
            Rectangle().fill(Theme.hairline).frame(height: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.l + 4) {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionTitle("Itémisation")
                        ForEach(comp.itemizedUnits, id: \.champion) { ItemizationCard(unit: $0) }
                    }

                    VStack(alignment: .leading, spacing: Theme.Space.s) {
                        SectionTitle(title: "Placement") {
                            Label("Avant", systemImage: "arrow.up")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(Theme.tertiaryText)
                        }
                        BoardView(units: comp.units)
                        if !comp.note.isEmpty {
                            Text(comp.note).font(.system(size: 10)).foregroundStyle(Theme.tertiaryText)
                        }
                    }

                    if !comp.levels.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionTitle("Plan de jeu")
                            ForEach(comp.levels, id: \.self) { BulletRow(text: $0, symbol: "arrow.up.right") }
                        }
                    }

                    VStack(alignment: .leading, spacing: Theme.Space.s) {
                        SectionTitle("À chercher dans le shop")
                        ShopStrip(units: comp.units)
                    }

                    if !comp.augments.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionTitle("Augments conseillés")
                            ForEach(comp.augments, id: \.self) { BulletRow(text: $0) }
                        }
                    }
                }
                .padding(.horizontal, Theme.Space.m)
                .padding(.top, Theme.Space.m)
                .padding(.bottom, Theme.Space.xl)
            }
            .scrollIndicators(.never)
        }
        .navigationTitle(comp.name)
        .onAppear { store.pinnedID = comp.id } // suivie dans la barre mini
    }

    /// En-tête fixe : retour, titre et copie restent visibles pendant le défilement.
    var header: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            HStack {
                Button { dismiss() } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                        Text("Compos").font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(Theme.secondaryText)
                    .frame(height: 26)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.escape, modifiers: [])
                .help("Retour à la liste (Échap)")
                Spacer()
                CopyToGameButton(comp: comp)
            }
            HStack(alignment: .center, spacing: Theme.Space.s) {
                TierBadge(tier: comp.tier, size: 24)
                Text(comp.name).font(.system(size: 15, weight: .bold)).lineLimit(1).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
                StyleTag(text: comp.style)
            }
        }
        .padding(.horizontal, Theme.Space.m)
        .padding(.bottom, Theme.Space.s)
    }
}

/// Les champions de la compo, du moins cher au plus cher, pour les repérer dans le shop.
struct ShopStrip: View {
    @Environment(Store.self) var store
    let units: [TFTMaxCore.Unit]

    var body: some View {
        let sorted = units.sorted {
            (store.catalog.championCost($0.champion) ?? 0, store.catalog.championName($0.champion))
                < (store.catalog.championCost($1.champion) ?? 0, store.catalog.championName($1.champion))
        }
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 5), spacing: Theme.Space.s) {
            ForEach(sorted, id: \.champion) { u in
                VStack(spacing: 3) {
                    ChampionIcon(id: u.champion, size: 34, carry: u.carry)
                    Text(store.catalog.championName(u.champion))
                        .font(.system(size: 9, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.75)
                    if let c = store.catalog.championCost(u.champion) {
                        Text("\(c) PO").font(.system(size: 9, weight: .bold).monospacedDigit())
                            .foregroundStyle(Theme.cost(c))
                    }
                }
            }
        }
    }
}

/// Un champion itémisé : portrait, nom, puis ses objets avec leur nom.
struct ItemizationCard: View {
    @Environment(Store.self) var store
    let unit: TFTMaxCore.Unit

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.m) {
            ChampionIcon(id: unit.champion, size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(store.catalog.championName(unit.champion)).font(.system(size: 13, weight: .semibold))
                    if unit.carry {
                        Text("CARRY")
                            .font(.system(size: 9, weight: .heavy)).tracking(0.4)
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(Theme.carry, in: Capsule())
                            .foregroundStyle(.black.opacity(0.85))
                    }
                }
                ForEach(Array(unit.items.enumerated()), id: \.offset) { _, item in
                    HStack(spacing: 6) {
                        ItemIcon(id: item, size: 18)
                        Text(store.catalog.itemName(item))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(1)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(unit.carry ? Theme.carry.opacity(0.07) : Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(unit.carry ? Theme.carry.opacity(0.35) : Theme.hairline, lineWidth: 1)
        )
    }
}
