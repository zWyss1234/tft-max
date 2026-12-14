import SwiftUI
import TFTMaxCore

struct CompListView: View {
    @Environment(Store.self) var store
    @State private var query = ""
    @FocusState private var searchFocused: Bool

    var body: some View {
        let comps = filterComps(store.file?.comps ?? [], query: query, catalog: store.catalog)
        VStack(spacing: 0) {
            searchField
                .padding(.horizontal, Theme.Space.m)
                .padding(.bottom, Theme.Space.s)

            if store.file == nil {
                empty("Aucune compo chargée", "Le fichier comps.json est introuvable ou illisible.", "tray")
            } else if comps.isEmpty {
                empty("Rien pour « \(query) »", "Essaie un nom de champion, d'objet ou de trait.", "magnifyingglass")
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        ForEach(Tier.allCases, id: \.self) { tier in
                            let group = comps.filter { $0.tier == tier }
                            if !group.isEmpty {
                                tierHeader(tier, count: group.count)
                                ForEach(group) { comp in
                                    NavigationLink(value: comp) { CompRow(comp: comp) }
                                        .buttonStyle(RowButtonStyle())
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Space.s)
                    .padding(.bottom, Theme.Space.m)
                }
                .scrollIndicators(.never)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .tftMaxPanelShown)) { _ in searchFocused = true }
    }

    var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.tertiaryText)
            TextField("Champion, objet ou compo", text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .focused($searchFocused)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.tertiaryText)
                }
                .buttonStyle(.plain)
                .help("Effacer la recherche")
            }
        }
        .padding(.horizontal, Theme.Space.s)
        .frame(height: 28)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(searchFocused ? Color.accentColor.opacity(0.7) : Theme.hairline, lineWidth: 1)
        )
    }

    func tierHeader(_ tier: Tier, count: Int) -> some View {
        HStack(spacing: 6) {
            Circle().fill(Theme.tier(tier)).frame(width: 6, height: 6)
            Text("Tier \(tier.rawValue)")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Theme.secondaryText)
            Text("\(count)")
                .font(.system(size: 10, weight: .semibold).monospacedDigit())
                .foregroundStyle(Theme.tertiaryText)
            Rectangle().fill(Theme.hairline).frame(height: 1)
        }
        .padding(.horizontal, Theme.Space.xs)
        .padding(.top, Theme.Space.m)
        .padding(.bottom, Theme.Space.xs)
    }

    func empty(_ title: String, _ detail: String, _ symbol: String) -> some View {
        VStack(spacing: Theme.Space.s) {
            Image(systemName: symbol).font(.system(size: 22)).foregroundStyle(Theme.tertiaryText)
            Text(title).font(.system(size: 13, weight: .semibold))
            Text(detail).font(.system(size: 11)).foregroundStyle(Theme.secondaryText).multilineTextAlignment(.center)
        }
        .padding(Theme.Space.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        RowBackground(pressed: configuration.isPressed) { configuration.label }
    }
}

private struct RowBackground<Content: View>: View {
    let pressed: Bool
    @ViewBuilder var content: Content
    @State private var hover = false

    var body: some View {
        content
            .padding(Theme.Space.s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(pressed ? Theme.surfaceHover : hover ? Theme.surface : .clear)
            )
            .contentShape(Rectangle())
            .onHover { hover = $0 }
            .animation(.easeOut(duration: 0.12), value: hover)
    }
}

struct CompRow: View {
    @Environment(Store.self) var store
    let comp: Comp

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            HStack(spacing: Theme.Space.s) {
                TierBadge(tier: comp.tier)
                VStack(alignment: .leading, spacing: 3) {
                    Text(comp.name)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                    StyleTag(text: comp.style)
                }
                Spacer(minLength: Theme.Space.s)
                if let carry = comp.itemizedUnits.first(where: \.carry) {
                    HStack(spacing: 2) {
                        ForEach(Array(carry.items.enumerated()), id: \.offset) { _, item in
                            ItemIcon(id: item, size: 18)
                        }
                    }
                    .help("Objets de \(store.catalog.championName(carry.champion))")
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.tertiaryText)
            }
            HStack(spacing: 4) {
                ForEach(comp.units, id: \.champion) { u in
                    ChampionIcon(id: u.champion, size: 28, carry: u.carry)
                }
            }
            .padding(.top, 2)
        }
        .accessibilityElement(children: .combine)
    }
}

extension Notification.Name {
    static let tftMaxPanelShown = Notification.Name("tftMaxPanelShown")
}
