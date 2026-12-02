import Foundation

/// Mode Concentration de macOS (Ne pas déranger, Sommeil, Travail…).
/// macOS note chaque Concentration active dans ~/Library/DoNotDisturb/DB/Assertions.json, qu'elle soit
/// lancée à la main ou par un horaire. PillChat lit ce fichier (il a déjà l'Accès complet au disque pour
/// les messages) : pendant une Concentration, les messages reçus ne font plus apparaître la pilule.
enum FocusStatus {
    private static let url = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/DoNotDisturb/DB/Assertions.json")
    private static var cache: (date: Date, active: Bool)?

    static var isActive: Bool {
        let date = (try? FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date) ?? .distantPast
        if let cache, cache.date == date { return cache.active }
        let active = read()
        cache = (date, active)
        dlog("Concentration : \(active ? "active" : "inactive")")
        return active
    }

    private static func read() -> Bool {
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entries = json["data"] as? [[String: Any]] else { return false }
        return entries.contains { ($0["storeAssertionRecords"] as? [Any])?.isEmpty == false }
    }
}
