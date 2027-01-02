import Foundation

public enum Tier: String, Codable, CaseIterable, Comparable, Sendable {
    case S, A, B, C
    public static func < (l: Tier, r: Tier) -> Bool {
        allCases.firstIndex(of: l)! < allCases.firstIndex(of: r)!
    }
}

public struct Unit: Codable, Hashable, Sendable {
    /// Identifiant Data Dragon du champion (ex. `DA_19_Ahri`).
    public var champion: String
    /// Identifiants Data Dragon des objets (0 à 3).
    public var items: [String]
    public var carry: Bool
    /// Rang 1 (devant) à 4 (derrière), colonne 1 à 7.
    public var row: Int?
    public var col: Int?

    public init(champion: String, items: [String], carry: Bool, row: Int?, col: Int?) {
        self.champion = champion; self.items = items; self.carry = carry; self.row = row; self.col = col
    }

    public init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        champion = try c.decode(String.self, forKey: .champion)
        items = try c.decodeIfPresent([String].self, forKey: .items) ?? []
        carry = try c.decodeIfPresent(Bool.self, forKey: .carry) ?? false
        row = try c.decodeIfPresent(Int.self, forKey: .row)
        col = try c.decodeIfPresent(Int.self, forKey: .col)
    }
}

public struct Comp: Codable, Identifiable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var tier: Tier
    public var style: String
    public var levels: [String]
    public var units: [Unit]
    public var augments: [String]
    public var note: String
    /// Champions à jouer en attendant la compo finale (identifiants Data Dragon).
    public var early: [String]
    /// Composants à prendre au carrousel, le plus utile d'abord.
    public var carousel: [String]

    public init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        tier = try c.decode(Tier.self, forKey: .tier)
        style = try c.decodeIfPresent(String.self, forKey: .style) ?? ""
        levels = try c.decodeIfPresent([String].self, forKey: .levels) ?? []
        units = try c.decode([Unit].self, forKey: .units)
        augments = try c.decodeIfPresent([String].self, forKey: .augments) ?? []
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        early = try c.decodeIfPresent([String].self, forKey: .early) ?? []
        carousel = try c.decodeIfPresent([String].self, forKey: .carousel) ?? []
    }

    /// Champions qui portent des objets, carry en premier.
    public var itemizedUnits: [Unit] {
        units.filter { !$0.items.isEmpty }.sorted { $0.carry && !$1.carry }
    }
}

public struct CompsFile: Codable, Sendable {
    public var set: Int
    public var patch: String
    public var updated: String
    public var ddragonVersion: String
    public var comps: [Comp]
    /// Codes du planificateur d'équipe par identifiant de champion (absents tant que Riot ne les publie pas).
    public var teamPlannerCodes: [String: Int]?
}
