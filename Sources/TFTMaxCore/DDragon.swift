import Foundation

/// Cache disque des fichiers Data Dragon (fr_FR) et des icônes.
public actor DDragonCache {
    public static let kinds = ["tft-champion", "tft-item", "tft-trait"]
    let root: URL

    public init(root: URL) { self.root = root }

    public static var defaultRoot: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("TFTMax/ddragon")
    }

    func jsonURL(_ kind: String, version: String) -> URL {
        root.appendingPathComponent(version).appendingPathComponent("\(kind).json")
    }

    /// Disque d'abord, réseau sinon (puis enregistré). `nil` si hors ligne et pas de cache.
    public func json(_ kind: String, version: String) async -> Data? {
        let local = jsonURL(kind, version: version)
        if let d = try? Data(contentsOf: local) { return d }
        let remote = URL(string: "https://ddragon.leagueoflegends.com/cdn/\(version)/data/fr_FR/\(kind).json")!
        guard let d = await fetch(remote) else { return nil }
        save(d, to: local)
        return d
    }

    public func image(at url: URL) async -> Data? {
        let parts = url.pathComponents.suffix(3) // <version>/img/<group>/<file> → garder groupe+fichier
        let local = root.appendingPathComponent("img").appendingPathComponent(parts.joined(separator: "/"))
        if let d = try? Data(contentsOf: local) { return d }
        guard let d = await fetch(url) else { return nil }
        save(d, to: local)
        return d
    }

    /// Retélécharge les fichiers de la version donnée.
    public func refresh(version: String) async throws {
        for kind in Self.kinds {
            let remote = URL(string: "https://ddragon.leagueoflegends.com/cdn/\(version)/data/fr_FR/\(kind).json")!
            guard let d = await fetch(remote) else { throw URLError(.cannotConnectToHost) }
            save(d, to: jsonURL(kind, version: version))
        }
    }

    /// Dernière version publiée par Riot.
    public func latestVersion() async -> String? {
        guard let d = await fetch(URL(string: "https://ddragon.leagueoflegends.com/api/versions.json")!),
              let v = try? JSONDecoder().decode([String].self, from: d) else { return nil }
        return v.first
    }

    private func fetch(_ url: URL) async -> Data? {
        guard let (d, r) = try? await URLSession.shared.data(from: url),
              (r as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return d
    }

    private func save(_ d: Data, to url: URL) {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? d.write(to: url)
    }
}
