import Foundation

/// Modelo de domínio usado pelas telas. A camada de UI só consome isso.
struct Receita: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let subtitle: String
    let minutes: Int
    let servings: Int
    let ingredients: [String]
    let steps: [String]
    let icon: String
    var photoAsset: String? = nil
    var tags: [String] = []
    var summary: String = ""
    var nutrition: String = ""
    var photoURL: URL? = nil

    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return true }
        let texto = ([name, subtitle, summary] + tags + ingredients).joined(separator: " ")
        return q.split(whereSeparator: \.isWhitespace).allSatisfy {
            texto.localizedStandardContains(String($0))
        }
    }
}

extension Recipe {
    init(_ receita: Receita) {
        self.init(
            id: receita.id, name: receita.name, subtitle: receita.subtitle,
            minutes: receita.minutes, servings: receita.servings,
            ingredients: receita.ingredients, steps: receita.steps, icon: receita.icon,
            photoAsset: receita.photoAsset, categories: receita.tags
        )
    }
}
