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

        if let data = try? JSONEncoder().encode(Array(current.sorted())),
           let encoded = String(data: data, encoding: .utf8) {
            raw = encoded
        }
    }
}

struct FavoriteButton: View {
    let recipeID: String

    @AppStorage("recipe.favoriteIDs") private var storedFavorites = "[]"

    private var isSaved: Bool { FavoriteRecipes.decode(storedFavorites).contains(recipeID) }

    var body: some View {
        Button {
            FavoriteRecipes.toggle(recipeID, in: &storedFavorites)
        } label: {
            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.orange)
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSaved ? "Remover das salvas" : "Salvar receita")
    }
}

