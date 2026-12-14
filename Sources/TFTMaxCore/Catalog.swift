import Foundation

/// Noms français et icônes venant de Data Dragon, avec repli lisible si une donnée manque.
public struct Catalog: Sendable {
    struct Entry: Decodable, Sendable {
        struct Image: Decodable, Sendable { let full: String?; let icon: String? }
        let name: String
        let cost: Int?
        let image: Image?
    }
    struct Wrapper: Decodable { let data: [String: Entry] }

    let champions: [String: Entry]
    let items: [String: Entry]

    public init(championsJSON: Data?, itemsJSON: Data?) {
        func parse(_ d: Data?) -> [String: Entry] {
            guard let d, let w = try? JSONDecoder().decode(Wrapper.self, from: d) else { return [:] }
            return w.data
        }
        champions = parse(championsJSON)
        items = parse(itemsJSON)
    }

    public var isEmpty: Bool { champions.isEmpty && items.isEmpty }

    public func championName(_ id: String) -> String { champions[id]?.name ?? Self.fallbackName(id) }
    public func championCost(_ id: String) -> Int? { champions[id]?.cost }
    public func itemName(_ id: String) -> String { items[id]?.name ?? Self.fallbackName(id) }

    public func championIconURL(_ id: String, version: String) -> URL? {
        guard let f = champions[id]?.image?.icon else { return nil }
        return URL(string: "https://ddragon.leagueoflegends.com/cdn/\(version)/img/tft-champion/\(f)")
    }

    public func itemIconURL(_ id: String, version: String) -> URL? {
        guard let f = items[id]?.image?.full else { return nil }
        return URL(string: "https://ddragon.leagueoflegends.com/cdn/\(version)/img/tft-item/\(f)")
    }

    /// `DA_19_Ahri` → `Ahri`, `DA_Akali_TrueDamage19` → `Akali`, `DA_InfinityEdge` → `Infinity Edge`.
    public static func fallbackName(_ id: String) -> String {
        var parts = id.split(separator: "_").map(String.init)
        if parts.first == "DA" { parts.removeFirst() }
        parts.removeAll { $0.allSatisfy(\.isNumber) }
        guard let first = parts.first else { return id }
        // Un nom suivi d'un suffixe technique (Akali_TrueDamage19) : on garde le nom.
        let words = parts.count > 1 && parts.last!.last!.isNumber ? [first] : parts
        return words.map { w in
            var out = ""
            for ch in w where !ch.isNumber {
                if ch.isUppercase, let last = out.last, last.isLowercase { out.append(" ") }
                out.append(ch)
            }
            return out
        }.joined(separator: " ")
    }
}
