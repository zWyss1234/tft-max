import Foundation

public enum CompsLoader {
    public static func load(from url: URL) throws -> CompsFile {
        try JSONDecoder().decode(CompsFile.self, from: Data(contentsOf: url))
    }

    /// Problèmes du fichier, en français. Vide si tout va bien.
    public static func validate(_ file: CompsFile) -> [String] {
        var msgs: [String] = []
        for comp in file.comps {
            var seen = Set<[Int]>()
            for u in comp.units {
                if u.items.count > 3 {
                    msgs.append("\(comp.name) : \(u.champion) a plus de 3 objets")
                }
                guard let r = u.row, let c = u.col else { continue }
                if !(1...4).contains(r) || !(1...7).contains(c) {
                    msgs.append("\(comp.name) : \(u.champion) est hors plateau (\(r), \(c))")
                } else if !seen.insert([r, c]).inserted {
                    msgs.append("\(comp.name) : case (\(r), \(c)) en double")
                }
            }
        }
        return msgs
    }
}
