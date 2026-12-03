import SwiftUI

enum FavoriteRecipes {
    static func decode(_ raw: String) -> Set<String> {
        guard let data = raw.data(using: .utf8),
              let array = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }

        return Set(array)
    }

    static func toggle(_ id: String, in raw: inout String) {
        var current = decode(raw)

        if current.contains(id) {
            current.remove(id)
        } else {
            current.insert(id)
        }

        if let data = try? JSONEncoder().encode(Array(current)),
           let encoded = String(data: data, encoding: .utf8) {
            raw = encoded
        }
    }
}

