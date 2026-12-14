import Foundation

/// Code du planificateur d'équipe de TFT : à coller dans le jeu pour surligner les champions dans le shop.
/// Format : "02" + 10 cases de 3 chiffres hexadécimaux (code du champion, 000 = vide) + "TFTSet<n>".
public enum TeamCode {
    public static func encode(_ championCodes: [Int], set: Int) -> String {
        let slots = Array(championCodes.prefix(10)) + Array(repeating: 0, count: max(0, 10 - championCodes.count))
        return "02" + slots.map { String(format: "%03x", $0) }.joined() + "TFTSet\(set)"
    }

    /// `nil` si un champion n'a pas de code connu (codes du set pas encore publiés).
    public static func make(units: [Unit], codes: [String: Int]?, set: Int) -> String? {
        guard let codes else { return nil }
        var list: [Int] = []
        for u in units {
            guard let c = codes[u.champion] else { return nil }
            list.append(c)
        }
        return list.isEmpty ? nil : encode(list, set: set)
    }
}
