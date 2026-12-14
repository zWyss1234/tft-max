import Foundation

func fold(_ s: String) -> String {
    s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "fr_FR"))
        .trimmingCharacters(in: .whitespaces)
}

/// Filtre le guide par texte (nom de compo, champion, objet) et trie par tier.
/// Ne prend que du texte : aucune donnée de partie.
public func filterComps(_ comps: [Comp], query: String, catalog: Catalog) -> [Comp] {
    let q = fold(query)
    let indexed = comps.enumerated().filter { _, comp in
        guard !q.isEmpty else { return true }
        var hay = [comp.name, comp.style]
        for u in comp.units {
            hay.append(catalog.championName(u.champion))
            hay += u.items.map(catalog.itemName)
        }
        return hay.contains { fold($0).contains(q) }
    }
    return indexed.sorted { ($0.element.tier, $0.offset) < ($1.element.tier, $1.offset) }.map(\.element)
}
