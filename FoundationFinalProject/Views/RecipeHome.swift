import SwiftUI

struct RecipeHome: View {

    @State private var selectedTab = 0
    @State private var selectedCategory: String? = nil
    @State private var searchText = ""

    @AppStorage("recipe.favoriteIDs")
    private var storedFavorites = "[]"

    private let recipes = SampleRecipes.all

    private let categories = [
        "Café da manhã",
        "Almoço",
        "Lanche",
        "Jantar",
        "Sobremesa",
        "Vegana",
        "Vegetariana"
    ]

    private var filteredRecipes: [Recipe] {
        recipes.filter { recipe in
            let matchesCategory = selectedCategory == nil
                || recipe.categories.contains(selectedCategory ?? "")
                || (recipe.categories.isEmpty && recipe.subtitle == selectedCategory)
            let matchesQuery = recipe.matches(searchText)
            return matchesCategory && matchesQuery
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                catalogScreen
            }
            .tabItem {
                Label("Catálogo", systemImage: "book.closed.fill")
            }
            .tag(0)

            NavigationStack {
                favoritesScreen
            }
            .tabItem {
                Label("Favoritos", systemImage: "bookmark.fill")
            }
            .tag(1)
        } 
        .tint(Palette.orange)
    }


    private var catalogScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                Text("Categorias")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 12)

               
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(categories, id: \.self) { category in
                            let isSelected = selectedCategory == category

                            Button {
                                withAnimation(.snappy) {
                                    selectedCategory = isSelected ? nil : category
                                }
                            } label: {
                                Text(category)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(isSelected ? .white : Palette.orange)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 11)
                                    .background(
                                        isSelected ? Palette.orange : Palette.paleOrange,
                                        in: Capsule()
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollClipDisabled()
                .padding(.top, 14)

                Text(selectedCategory ?? "Receitas")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 28)

                if filteredRecipes.isEmpty {
                    let isSearching = !searchText.trimmingCharacters(in: .whitespaces).isEmpty

                    emptyState(
                        title: isSearching ? "Nenhum resultado encontrado" : "Nenhuma receita cadastrada",
                        message: isSearching
                            ? "Tente buscar por outro nome ou ingrediente."
                            : "As receitas aparecerão aqui quando forem adicionadas.",
                        icon: isSearching ? "magnifyingglass" : "book.closed"
                    )
                    .padding(.top, 16)
                } else {
                    ForEach(filteredRecipes) { recipe in
                        recipeCard(recipe)
                            .padding(.top, 16)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.background)
        .navigationTitle("Catálogo")
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Buscar receitas ou ingredientes"
        )
    }

 
    private var favoritesScreen: some View {
        let ids = FavoriteRecipes.decode(storedFavorites)
        let favorites = recipes.filter { ids.contains($0.id) }

        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                if favorites.isEmpty {
                    emptyState(
                        title: "Nenhum favorito salvo",
                        message: "Suas receitas favoritas aparecerão aqui.",
                        icon: "bookmark"
                    )
                    .padding(.top, 16)
                } else {
                    ForEach(favorites) { recipe in
                        recipeCard(recipe)
                            .padding(.top, 16)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.background)
        .navigationTitle("Salvas")
    }

    private func recipeCard(_ recipe: Recipe) -> some View {
        NavigationLink {
            RecipeDetailView(recipe: recipe)
        } label: {
            HStack(spacing: 15) {
                Image(systemName: recipe.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(Palette.orange)
                    .frame(width: 60, height: 60)
                    .background(
                        Palette.paleOrange,
                        in: RoundedRectangle(cornerRadius: 16)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Palette.ink)
 
                    Text("\(recipe.subtitle) • \(recipe.minutes) min")
                        .font(.system(size: 15))
                        .foregroundStyle(Palette.muted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Palette.muted)
            }
            .padding(16)
            .background(
                Palette.paper,
                in: RoundedRectangle(cornerRadius: 22)
            )
        }
        .buttonStyle(.plain)
    }

    
    private func emptyState(
        title: String,
        message: String,
        icon: String
    ) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(Palette.orange)

            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.ink)

            Text(message)
                .font(.system(size: 15))
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 42)
        .padding(.horizontal, 20)
        .background(
            Palette.paper,
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
}
