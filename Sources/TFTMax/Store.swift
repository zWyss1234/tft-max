import AppKit
import Observation
import TFTMaxCore

@MainActor @Observable
final class Store {
    var file: CompsFile?
    var catalog = Catalog(championsJSON: nil, itemsJSON: nil)
    var error: String?
    var warnings: [String] = []
    var info: String?
    var images: [URL: NSImage] = [:]
    @ObservationIgnored private var pending: Set<URL> = []

    let cache = DDragonCache(root: DDragonCache.defaultRoot)

    /// Mode mini : une petite barre avec la compo suivie, au lieu du grand panneau.
    var compact = UserDefaults.standard.bool(forKey: "compact") {
        didSet {
            UserDefaults.standard.set(compact, forKey: "compact")
            onCompactChange?(compact)
        }
    }
    /// Dernière compo ouverte, affichée dans la barre mini.
    var pinnedID = UserDefaults.standard.string(forKey: "pinnedID") {
        didSet { UserDefaults.standard.set(pinnedID, forKey: "pinnedID") }
    }
    var pinned: Comp? { file?.comps.first { $0.id == pinnedID } }

    /// Codes du planificateur : ceux de comps.json, sinon ceux publiés depuis sur CommunityDragon.
    var fetchedPlannerCodes: [String: Int]?
    var plannerCodes: [String: Int]? { file?.teamPlannerCodes ?? fetchedPlannerCodes }

    /// Code du planificateur de TFT pour une compo (`nil` si un champion n'a pas de code).
    func teamCode(for comp: Comp) -> String? {
        guard let f = file else { return nil }
        return TeamCode.make(units: comp.units, codes: plannerCodes, set: f.set)
    }

    /// Message bref en bas du panneau (ex. « Code copié »).
    var toast: String?
    @ObservationIgnored private var toastTask: Task<Void, Never>?

    func showToast(_ text: String) {
        toast = text
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled { toast = nil }
        }
    }

    /// Copie le code dans le presse-papiers ; collé dans le planificateur de TFT,
    /// les champions sont surlignés dans le shop (fonction officielle du jeu).
    func copy(_ comp: Comp) {
        guard let code = teamCode(for: comp) else {
            showToast("Code indisponible : il manque un champion de cette compo")
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        showToast("Code copié · colle-le dans le planificateur de TFT (⌘V)")
    }

    func fetchPlannerCodesIfNeeded() async {
        guard let f = file, f.teamPlannerCodes == nil, fetchedPlannerCodes == nil else { return }
        let url = URL(string: "https://raw.communitydragon.org/latest/plugins/rcp-be-lol-game-data/global/default/v1/tftchampions-teamplanner.json")!
        struct Entry: Decodable { let character_id: String; let team_planner_code: Int }
        guard let (d, _) = try? await URLSession.shared.data(from: url),
              let all = try? JSONDecoder().decode([String: [Entry]].self, from: d),
              let list = all["TFTSet\(f.set)"] else { return }
        fetchedPlannerCodes = Dictionary(list.map { ($0.character_id, $0.team_planner_code) }, uniquingKeysWith: { a, _ in a })
    }

    @ObservationIgnored var onCompactChange: ((Bool) -> Void)?
    @ObservationIgnored var onHide: (() -> Void)?

    /// Liste publiée sur GitHub, mise à jour chaque semaine par l'agent méta.
    static let remoteURL = URL(string: "https://raw.githubusercontent.com/zWyss1234/tft-max/main/Data/comps.json")!
    static let remoteCache = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("TFTMax/comps-en-ligne.json")

    /// Le `comps.json` le plus récent (champ « updated ») parmi : réglage `compsPath`,
    /// copie du dépôt local, dernière liste téléchargée, copie rangée dans l'app.
    var compsURL: URL {
        if let p = UserDefaults.standard.string(forKey: "compsPath") {
            return URL(fileURLWithPath: (p as NSString).expandingTildeInPath)
        }
        let repo = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Claude/Projects/tft-max/Data/comps.json")
        let candidates = [repo, Self.remoteCache, Bundle.main.url(forResource: "comps", withExtension: "json")]
            .compactMap { $0 }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
        func updated(_ u: URL) -> String { (try? CompsLoader.load(from: u))?.updated ?? "" }
        // À date égale, l'ordre ci-dessus l'emporte (le dépôt local d'abord).
        return candidates.enumerated().max { a, b in
            let (ua, ub) = (updated(a.element), updated(b.element))
            return ua == ub ? a.offset > b.offset : ua < ub
        }?.element ?? repo
    }

    /// Télécharge la dernière liste publiée ; si elle est plus récente, l'affiche.
    func checkForUpdate() async {
        var req = URLRequest(url: Self.remoteURL)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200,
              let remote = try? JSONDecoder().decode(CompsFile.self, from: data),
              CompsLoader.validate(remote).isEmpty else { return }
        let current = file?.updated ?? ""
        guard remote.updated > current else { return }
        try? FileManager.default.createDirectory(at: Self.remoteCache.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard (try? data.write(to: Self.remoteCache, options: .atomic)) != nil else { return }
        reload()
        showToast("Compos mises à jour · patch \(remote.patch)")
    }

    var version: String { file?.ddragonVersion ?? "16.24.1" }

    func reload() {
        do {
            let f = try CompsLoader.load(from: compsURL)
            file = f
            warnings = CompsLoader.validate(f)
            error = nil
        } catch {
            // On garde la dernière version valide affichée.
            self.error = "comps.json illisible : \(Self.describe(error))"
        }
        Task { await loadCatalog() }
    }

    func loadCatalog() async {
        let v = version
        let champs = await cache.json("tft-champion", version: v)
        let items = await cache.json("tft-item", version: v)
        catalog = Catalog(championsJSON: champs, itemsJSON: items)
        await fetchPlannerCodesIfNeeded()
        if catalog.isEmpty { info = "Hors ligne : noms de secours, sans icônes." }
    }

    func refreshRiot() async {
        do {
            try await cache.refresh(version: version)
            await loadCatalog()
            var msg = "Données Riot \(version) à jour."
            if let latest = await cache.latestVersion(), latest != version {
                msg += " Riot a publié \(latest) : mets à jour « ddragonVersion » dans comps.json au prochain set/patch."
            }
            info = msg
        } catch {
            info = "Impossible de joindre Data Dragon (pas de réseau ?)."
        }
    }

    func image(_ url: URL?) -> NSImage? {
        guard let url else { return nil }
        if let i = images[url] { return i }
        guard !pending.contains(url) else { return nil }
        pending.insert(url)
        Task {
            if let d = await cache.image(at: url), let img = NSImage(data: d) { images[url] = img }
        }
        return nil
    }

    static func describe(_ e: Error) -> String {
        if case let DecodingError.dataCorrupted(c) = e { return c.debugDescription }
        if case let DecodingError.keyNotFound(k, c) = e {
            return "champ « \(k.stringValue) » manquant (\(c.codingPath.map(\.stringValue).joined(separator: ".")))"
        }
        if case let DecodingError.typeMismatch(_, c) = e {
            return "mauvais type à « \(c.codingPath.map(\.stringValue).joined(separator: ".")) »"
        }
        return e.localizedDescription
    }
}
