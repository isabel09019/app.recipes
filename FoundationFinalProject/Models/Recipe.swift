import Foundation
import SwiftUI

struct Recipe: Identifiable, Hashable, Sendable, Codable {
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
    var summary: String = ""
    var nutrition: String = ""
    var photoURL: URL? = nil

    func matches(_ query: String) -> Bool {
        let words = query.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return true }
        let searchableText = ([name, subtitle, summary] + categories + ingredients).joined(separator: " ")
        return words.allSatisfy { searchableText.localizedStandardContains(String($0)) }
    }
}

struct RecipeStep: Identifiable, Hashable, Sendable, Codable {
    let id: String
    let title: String
    let text: String
    let minutes: Int?
}

#Preview {
    RecipeHome()
}
