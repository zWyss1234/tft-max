import SwiftUI
import TFTMaxCore

struct CompListView: View {
    @Environment(Store.self) var store
    @State private var query = ""

    var body: some View {
        let comps = filterComps(store.file?.comps ?? [], query: query, catalog: store.catalog)
        VStack(spacing: 6) {
            TextField("Chercher un champion, un objet, une compo…", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 12)

            if store.file == nil {
                ContentUnavailableView("Aucune compo", systemImage: "tray",
                                       description: Text("comps.json introuvable ou illisible."))
            } else if comps.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List {
                    ForEach(Tier.allCases, id: \.self) { tier in
                        let group = comps.filter { $0.tier == tier }
                        if !group.isEmpty {
                            Section("Tier \(tier.rawValue)") {
                                ForEach(group) { comp in
                                    NavigationLink(value: comp) { CompRow(comp: comp) }
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
}

struct CompRow: View {
    let comp: Comp
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                TierBadge(tier: comp.tier)
                VStack(alignment: .leading, spacing: 1) {
                    Text(comp.name).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Text(comp.style).font(.caption).foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 3) {
                ForEach(comp.units, id: \.champion) { u in
                    ChampionIcon(id: u.champion, size: 26)
                        .overlay(alignment: .topTrailing) {
                            if u.carry { Image(systemName: "star.fill").font(.system(size: 8)).foregroundStyle(.yellow) }
                        }
                }
            }
        }
        .padding(.vertical, 3)
    }
}
