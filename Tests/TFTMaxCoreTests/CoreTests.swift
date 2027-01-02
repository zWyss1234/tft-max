import Foundation
import Testing
@testable import TFTMaxCore

let sampleJSON = """
{ "set": 19, "patch": "19.1", "updated": "2026-12-14", "ddragonVersion": "16.24.1",
  "comps": [
    { "id": "b", "name": "Compo B", "tier": "A", "style": "Fast 8", "levels": ["niv. 8 au 4-2"],
      "units": [ { "champion": "DA_19_Ahri", "items": ["DA_JeweledGauntlet"], "carry": true, "row": 4, "col": 1 } ],
      "augments": [], "note": "" },
    { "id": "a", "name": "Compo A", "tier": "S", "style": "Reroll", "levels": [],
      "units": [ { "champion": "DA_19_Zac", "items": [], "carry": false, "row": 1, "col": 4 } ],
      "augments": [], "note": "" }
  ] }
"""

let champsJSON = """
{"data":{"DA_19_Ahri":{"id":"DA_19_Ahri","name":"Ahri","cost":4,"image":{"full":"DA_19_Ahri_Splash.png","icon":"DA_19_Ahri.png"}},
"DA_19_Zac":{"id":"DA_19_Zac","name":"Zac","cost":1,"image":{"full":"x.png","icon":"DA_19_Zac.png"}}}}
"""
let itemsJSON = """
{"data":{"DA_JeweledGauntlet":{"id":"DA_JeweledGauntlet","name":"Gantelet orné de joyaux","image":{"full":"DA_JeweledGauntlet.png"}},
"DA_Shard":{"id":"DA_Shard","name":"Éclat de glace","image":{"full":"DA_Shard.png"}}}}
"""

func tmpFile(_ s: String) throws -> URL {
    let u = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
    try s.write(to: u, atomically: true, encoding: .utf8)
    return u
}

@Suite struct LoaderTests {
    @Test func decodesSample() throws {
        let f = try CompsLoader.load(from: tmpFile(sampleJSON))
        #expect(f.patch == "19.1")
        #expect(f.comps.count == 2)
        #expect(f.comps[0].units[0].carry)
        #expect(f.comps[1].tier == .S)
    }

    @Test func earlyAndCarouselAreOptional() throws {
        #expect(try CompsLoader.load(from: tmpFile(sampleJSON)).comps[0].early.isEmpty)
        let withThem = sampleJSON.replacingOccurrences(
            of: "\"id\": \"b\",",
            with: "\"id\": \"b\", \"early\": [\"DA_19_Zac\"], \"carousel\": [\"DA_Component_BFSword\", \"DA_Component_RecurveBow\"],")
        let c = try CompsLoader.load(from: tmpFile(withThem)).comps[0]
        #expect(c.early == ["DA_19_Zac"])
        #expect(c.carousel == ["DA_Component_BFSword", "DA_Component_RecurveBow"])
    }

    @Test func brokenJSONThrows() throws {
        #expect(throws: (any Error).self) { try CompsLoader.load(from: tmpFile("{ \"set\": ")) }
    }

    @Test func validateFlagsBadBoard() throws {
        var f = try CompsLoader.load(from: tmpFile(sampleJSON))
        #expect(CompsLoader.validate(f).isEmpty)
        f.comps[0].units.append(Unit(champion: "DA_19_Zac", items: ["a", "b", "c", "d"], carry: false, row: 4, col: 1))
        f.comps[0].units.append(Unit(champion: "DA_19_X", items: [], carry: false, row: 5, col: 9))
        let msgs = CompsLoader.validate(f)
        #expect(msgs.contains { $0.contains("double") })
        #expect(msgs.contains { $0.contains("hors plateau") })
        #expect(msgs.contains { $0.contains("objets") })
    }
}

@Suite struct CatalogTests {
    let cat = Catalog(championsJSON: Data(champsJSON.utf8), itemsJSON: Data(itemsJSON.utf8))

    @Test func frenchNames() {
        #expect(cat.championName("DA_19_Ahri") == "Ahri")
        #expect(cat.championCost("DA_19_Ahri") == 4)
        #expect(cat.itemName("DA_JeweledGauntlet") == "Gantelet orné de joyaux")
        #expect(cat.championIconURL("DA_19_Ahri", version: "16.24.1")?.absoluteString
                == "https://ddragon.leagueoflegends.com/cdn/16.24.1/img/tft-champion/DA_19_Ahri.png")
        #expect(cat.itemIconURL("DA_Shard", version: "1")?.lastPathComponent == "DA_Shard.png")
    }

    @Test func fallbacks() {
        #expect(Catalog.fallbackName("DA_19_Ahri") == "Ahri")
        #expect(Catalog.fallbackName("DA_Akali_TrueDamage19") == "Akali")
        #expect(Catalog.fallbackName("DA_InfinityEdge") == "Infinity Edge")
        let empty = Catalog(championsJSON: nil, itemsJSON: nil)
        #expect(empty.championName("DA_19_Zac") == "Zac")
        #expect(empty.championCost("DA_19_Zac") == nil)
        #expect(empty.championIconURL("DA_19_Zac", version: "1") == nil)
        #expect(cat.itemName("DA_Unknown_Thing") == "Unknown Thing")
    }
}

@Suite struct SearchTests {
    let cat = Catalog(championsJSON: Data(champsJSON.utf8), itemsJSON: Data(itemsJSON.utf8))

    func comps() throws -> [Comp] { try CompsLoader.load(from: tmpFile(sampleJSON)).comps }

    @Test func emptyQuerySortsByTier() throws {
        #expect(filterComps(try comps(), query: "", catalog: cat).map(\.id) == ["a", "b"])
    }

    @Test func championAndCase() throws {
        #expect(filterComps(try comps(), query: "AHRI", catalog: cat).map(\.id) == ["b"])
        #expect(filterComps(try comps(), query: " zac ", catalog: cat).map(\.id) == ["a"])
    }

    @Test func itemAndAccents() throws {
        #expect(filterComps(try comps(), query: "gantelet orne", catalog: cat).map(\.id) == ["b"])
        #expect(filterComps(try comps(), query: "compo", catalog: cat).count == 2)
        #expect(filterComps(try comps(), query: "zzz", catalog: cat).isEmpty)
    }
}

@Suite struct TeamCodeTests {
    @Test func matchesKnownSet16Example() {
        // Exemple réel (github.com/ttkienn/TFT-Team-Planner-Code) : 9 champions + 1 case vide.
        let codes = [856, 26, 52, 861, 859, 818, 37, 822, 817]
        #expect(TeamCode.encode(codes, set: 16) == "0235801a03435d35b332025336331000TFTSet16")
    }

    @Test func buildsFromUnitsOrNilWhenUnknown() {
        let units = [Unit(champion: "A", items: [], carry: true, row: 4, col: 1),
                     Unit(champion: "B", items: [], carry: false, row: 1, col: 4)]
        #expect(TeamCode.make(units: units, codes: ["A": 1001, "B": 1085], set: 19)
                == "023e943d" + String(repeating: "000", count: 8) + "TFTSet19")
        #expect(TeamCode.make(units: units, codes: ["A": 1001], set: 19) == nil)
        #expect(TeamCode.make(units: units, codes: nil, set: 19) == nil)
    }
}
