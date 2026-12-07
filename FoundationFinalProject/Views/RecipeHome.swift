import SwiftUI

struct RecipeHome: View {

    @State private var selectedTab = 0
    @State private var selectedCategory: String? = nil
    @State private var searchText = ""
    @State private var store = ReceitasStore()

    private var recipes: [Recipe] { store.receitas }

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
                Label("Salvas", systemImage: "bookmark.fill")
            }
            .tag(1)
        } 
        .tint(Palette.orange)
        .environment(store)
        .task { await store.carregar() }
    }


    private var catalogScreen: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {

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

                if store.estaCarregando && recipes.isEmpty {
                    ProgressView("Carregando receitas...")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 32)
                } else if let erro = store.erro, recipes.isEmpty {
                    emptyState(title: "Não foi possível carregar", message: erro, icon: "exclamationmark.triangle")
                        .padding(.top, 16)
                    Button("Tentar novamente") {
                        Task { await store.carregar(forcar: true) }
                    }
                    .foregroundStyle(Palette.orange)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                } else if filteredRecipes.isEmpty {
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    RecipePhotoCreditsView()
                } label: {
                    Image(systemName: "photo")
                }
                .accessibilityLabel("Créditos das fotos")
            }
        }
    }

 
    private var favoritesScreen: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                if let erro = store.erroSalvas {
                    Text(erro)
                        .font(.system(size: 13))
                        .foregroundStyle(.red)
                        .padding(.top, 12)
                }

                if store.salvas.isEmpty {
                    emptyState(
                        title: "Nenhuma receita salva",
                        message: "Toque no marcador de uma receita para salvá-la aqui.",
                        icon: "bookmark"
                    )
                    .padding(.top, 16)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(store.salvas) { recipe in
                            recipeCard(recipe, compact: true)
                        }
                    }
                    .padding(.top, 16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.background)
        .navigationTitle("Salvas")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    RecipePhotoCreditsView()
                } label: {
                    Image(systemName: "photo")
                }
                .accessibilityLabel("Créditos das fotos")
            }
        }
    }

    @ViewBuilder
    private func recipeCard(_ recipe: Recipe, compact: Bool = false) -> some View {
        if compact {
            VStack(alignment: .leading, spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    RecipePhoto(recipe: recipe)
                        .frame(height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                    FavoriteButton(recipe: recipe)
                        .background(.regularMaterial, in: Circle())
                        .padding(6)
                }

                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    recipeCardText(recipe, compact: true)
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 164, alignment: .topLeading)
            .padding(10)
            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
        } else {
            HStack(spacing: 15) {
                NavigationLink {
                    RecipeDetailView(recipe: recipe)
                } label: {
                    HStack(spacing: 15) {
                        RecipePhoto(recipe: recipe)
                            .frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        recipeCardText(recipe)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Palette.muted)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                FavoriteButton(recipe: recipe)
            }
            .padding(16)
            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
        }
    }

    private func recipeCardText(_ recipe: Recipe, compact: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(recipe.name)
                .font(.system(size: compact ? 16 : 18, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(recipe.subtitle) • \(recipe.minutes) min")
                .font(.system(size: compact ? 13 : 15))
                .foregroundStyle(Palette.muted)
                .lineLimit(compact ? 2 : 1)
        }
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
