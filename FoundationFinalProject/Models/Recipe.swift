import Combine
import SwiftUI


struct Recipe: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let minutes: Int
    let servings: Int
    let ingredients: [String]
    let steps: [String]
    let icon: String
    var photoAsset: String? = nil
    var detailedSteps: [RecipeStep] = []
    var categories: [String] = []

    func matches(_ query: String) -> Bool {
        let words = query.split(whereSeparator: { $0.isWhitespace })
        if words.isEmpty { return true }

        let searchableText = ([name, subtitle] + categories + ingredients).joined(separator: " ")

        return words.allSatisfy {
            searchableText.localizedStandardContains(String($0))
        }
    }
}


struct RecipeStep: Identifiable, Hashable {
    let id: String
    let title: String
    let text: String
    let minutes: Int?
}

#Preview {
    RecipeHome()
}
