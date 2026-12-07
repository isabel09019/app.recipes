import SwiftUI

struct FavoriteButton: View {
    let recipe: Recipe

    @Environment(ReceitasStore.self) private var store

    private var isSaved: Bool { store.estaSalva(recipe.id) }

    var body: some View {
        Button {
            store.alternarSalva(recipe)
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
