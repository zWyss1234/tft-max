import SwiftUI
import TFTMaxCore

struct CompDetailView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) private var dismiss
    let comp: Comp

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.xl) {
                VStack(alignment: .leading, spacing: Theme.Space.m) {
                    Button { dismiss() } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                            Text("Compos").font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(Theme.secondaryText)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.escape, modifiers: [])
                    .help("Retour à la liste (Échap)")

                    HStack(alignment: .center, spacing: Theme.Space.s) {
                        TierBadge(tier: comp.tier, size: 26)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(comp.name).font(.system(size: 16, weight: .bold)).lineLimit(2)
                            StyleTag(text: comp.style)
                        }
                    }

                    CopyToGameButton(comp: comp)
                }

                VStack(alignment: .leading, spacing: Theme.Space.s) {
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
                    SectionTitle("Équipe finale")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: Theme.Space.s)],
                              alignment: .leading, spacing: Theme.Space.m) {
                        ForEach(comp.units.sorted(by: cheaperFirst), id: \.champion) { u in
                            VStack(spacing: 4) {
                                ChampionIcon(id: u.champion, size: 36, carry: u.carry)
                                Text(store.catalog.championName(u.champion))
                                    .font(.system(size: 10, weight: .medium)).lineLimit(1)
                                if let c = store.catalog.championCost(u.champion) {
                                    Text("\(c) PO").font(.system(size: 9, weight: .semibold).monospacedDigit())
                                        .foregroundStyle(Theme.cost(c))
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }

                if !comp.augments.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionTitle("Augments conseillés")
                        ForEach(comp.augments, id: \.self) { BulletRow(text: $0) }
                    }
                }
            }
            .padding(.horizontal, Theme.Space.m)
            .padding(.top, Theme.Space.xs)
            .padding(.bottom, Theme.Space.xl)
        }
        .scrollIndicators(.never)
        .navigationTitle(comp.name)
        .onAppear { store.pinnedID = comp.id } // suivie dans la barre mini
    }

    func cheaperFirst(_ a: TFTMaxCore.Unit, _ b: TFTMaxCore.Unit) -> Bool {
        (store.catalog.championCost(a.champion) ?? 0) < (store.catalog.championCost(b.champion) ?? 0)
    }
}

/// Un champion itémisé : portrait, nom, puis ses objets avec leur nom.
struct ItemizationCard: View {
    @Environment(Store.self) var store
    let unit: TFTMaxCore.Unit

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.m) {
            ChampionIcon(id: unit.champion, size: 44)
            VStack(alignment: .leading, spacing: 6) {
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
                    HStack(spacing: Theme.Space.s) {
                        ItemIcon(id: item, size: 22)
                        Text(store.catalog.itemName(item))
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(1)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Space.m)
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
