import SwiftUI
import UIKit

// MARK: - Modelos e Dados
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
    var tags: [String] = []
    var summary: String = ""
    var nutrition: String = ""
    var photoURL: URL? = nil

    func matches(_ query: String) -> Bool {
        let words = query.split(whereSeparator: { $0.isWhitespace })
        if words.isEmpty { return true }
        let searchableText = ([name, subtitle, summary] + tags + ingredients)
            .joined(separator: " ")
        return words.allSatisfy { searchableText.localizedStandardContains(String($0)) }
    }
}

enum SampleRecipes {
    static let all: [Recipe] = [
        Recipe(
            id: "pao-com-ovo",
            name: "Pão com ovo",
            subtitle: "Café da manhã",
            minutes: 10,
            servings: 1,
            ingredients: [
                "1 fatia de pão integral",
                "1 ovo",
                "1 colher de chá de azeite",
                "Sal e pimenta a gosto"
            ],
            steps: [
                "Toste o pão integral dos dois lados até ficar crocante.",
                "Aqueça o azeite na frigideira. Quebre o ovo e cozinhe até a clara e a gema firmarem.",
                "Coloque o ovo sobre o pão e finalize com sal e pimenta."
            ],
            icon: "frying.pan",
            photoAsset: "PaoComOvo"
        ),
        Recipe(
            id: "iogurte-com-banana",
            name: "Iogurte com banana",
            subtitle: "Lanche",
            minutes: 5,
            servings: 1,
            ingredients: [
                "1 pote de iogurte natural",
                "1 banana",
                "2 colheres de sopa de aveia"
            ],
            steps: [
                "Corte a banana em rodelas.",
                "Coloque o iogurte em uma tigela e sirva com a banana e a aveia."
            ],
            icon: "carrot"
        ),
        Recipe(
            id: "salada-de-grao-de-bico",
            name: "Salada de grão-de-bico",
            subtitle: "Almoço",
            minutes: 15,
            servings: 2,
            ingredients: [
                "1 xícara de grão-de-bico cozido",
                "1 tomate",
                "½ pepino",
                "Azeite e limão a gosto"
            ],
            steps: [
                "Pique o tomate e o pepino.",
                "Misture com o grão-de-bico e tempere com azeite e limão."
            ],
            icon: "leaf"
        )
    ]
}

// MARK: - Paleta de Cores
private enum Palette {
    static let background = Color(red: 0.93, green: 0.96, blue: 0.88)
    static let paper = Color(red: 1, green: 0.99, blue: 0.96)
    static let orange = Color(red: 0.72, green: 0.24, blue: 0.08)
    static let paleOrange = Color(red: 1, green: 0.91, blue: 0.83)
    static let ink = Color(red: 0.15, green: 0.20, blue: 0.12)
    static let muted = Color(red: 0.34, green: 0.39, blue: 0.29)
}

// MARK: - Gerenciador de Favoritos
private enum FavoriteRecipes {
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

// MARK: - Tela Principal (Abas)
struct RecipeHome: View {
    @State private var store = ReceitasStore()
    @State private var query = ""
    @AppStorage("recipe.favoriteIDs") private var storedFavorites = "[]"

    private var recipes: [Recipe] { store.receitas }

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        TabView {
            NavigationStack {
                searchScreen
                    .toolbar(.hidden, for: .navigationBar)
            }
            .tabItem { Label("Pesquisa", systemImage: "magnifyingglass") }

            NavigationStack {
                favoritesScreen
                    .toolbar(.hidden, for: .navigationBar)
            }
            .tabItem { Label("Favoritos", systemImage: "heart") }
        }
        .tint(Palette.orange)
        .task { await store.carregar() }
    }

    // MARK: Tela de Pesquisa
    private var searchScreen: some View {
        let results = recipes.filter { $0.matches(query) }

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Recipe")
                    .font(.system(.largeTitle, design: .serif).weight(.bold))
                    .foregroundStyle(Palette.orange)

                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Palette.orange)
                    TextField("Receita ou ingrediente", text: $query)
                        .submitLabel(.search)
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Palette.muted)
                        }
                    }
                }
                .frame(minHeight: 52)
                .padding(.horizontal, 14)
                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 14))

                Text(isSearching ? "Resultados" : "Receitas")
                    .font(.system(.title2, design: .serif).weight(.semibold))

                if store.estaCarregando && recipes.isEmpty {
                    loadingState
                } else if let erro = store.erro, recipes.isEmpty {
                    errorState(erro)
                } else {
                    if let erro = store.erro {
                        errorState(erro, compact: true)
                    }

                    if results.isEmpty {
                        if isSearching {
                            emptyState(
                                "Nenhuma receita encontrada",
                                "Tente buscar outro nome ou ingrediente.",
                                icon: "magnifyingglass"
                            )
                        } else {
                            emptyState(
                                "Nenhuma receita no Notion",
                                "Adicione receitas à base \"Receitas\" para vê-las aqui.",
                                icon: "tray"
                            )
                        }
                    } else {
                        ForEach(results) { recipe in
                            recipeLink(recipe, featured: !isSearching && recipe.id == recipes.first?.id)
                        }
                    }
                }
            }
            .padding(22)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(Palette.ink)
        .background(Palette.background.ignoresSafeArea())
        .refreshable { await store.carregar(forcar: true) }
    }

    // MARK: Tela de Favoritos
    private var favoritesScreen: some View {
        let ids = FavoriteRecipes.decode(storedFavorites)
        let favorites = recipes.filter { ids.contains($0.id) }

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Favoritos")
                    .font(.system(.largeTitle, design: .serif).weight(.bold))
                    .foregroundStyle(Palette.orange)

                if store.estaCarregando && recipes.isEmpty {
                    loadingState
                } else if let erro = store.erro, recipes.isEmpty {
                    errorState(erro)
                } else {
                    if let erro = store.erro {
                        errorState(erro, compact: true)
                    }

                    if favorites.isEmpty {
                        emptyState(
                            "Nenhuma receita salva",
                            "Toque no coração de uma receita para encontrá-la aqui.",
                            icon: "heart"
                        )
                    } else {
                        ForEach(favorites) { recipe in
                            recipeLink(recipe)
                        }
                    }
                }
            }
            .padding(22)
        }
        .foregroundStyle(Palette.ink)
        .background(Palette.background.ignoresSafeArea())
        .refreshable { await store.carregar(forcar: true) }
    }

    // MARK: Componentes Visuais
    private func recipeLink(_ recipe: Recipe, featured: Bool = false) -> some View {
        NavigationLink {
            RecipeDetail(recipe: recipe, storedFavorites: $storedFavorites)
        } label: {
            if featured {
                VStack(spacing: 0) {
                    RecipePhoto(recipe: recipe, height: 192)
                    recipeCaption(recipe)
                        .padding(16)
                }
                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 18))
                .clipShape(RoundedRectangle(cornerRadius: 18))
            } else {
                HStack(spacing: 14) {
                    Image(systemName: recipe.icon)
                        .font(.title2)
                        .foregroundStyle(Palette.orange)
                        .frame(width: 52, height: 52)
                        .background(Palette.paleOrange, in: RoundedRectangle(cornerRadius: 12))

                    recipeCaption(recipe)
                }
                .padding(14)
                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .buttonStyle(.plain)
    }

    private func recipeCaption(_ recipe: Recipe) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.subtitle.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.orange)
                Text(recipe.name)
                    .font(.system(.headline, design: .serif))
                    .foregroundStyle(Palette.ink)
                let resumo = detalhes(recipe)
                if !resumo.isEmpty {
                    Text(resumo)
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Palette.muted)
        }
    }

    private func detalhes(_ recipe: Recipe) -> String {
        var partes: [String] = []
        if recipe.minutes > 0 {
            partes.append("\(recipe.minutes) min")
        }
        if recipe.servings > 0 {
            partes.append("\(recipe.servings) \(recipe.servings == 1 ? "porção" : "porções")")
        }
        return partes.joined(separator: " • ")
    }

    private func emptyState(_ title: String, _ message: String, icon: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(Palette.orange)
            Text(title)
                .font(.system(.headline, design: .serif))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(Palette.orange)
            Text("Buscando receitas no Notion…")
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func errorState(_ message: String, compact: Bool = false) -> some View {
        VStack(spacing: compact ? 8 : 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(compact ? .title3 : .largeTitle)
                .foregroundStyle(Palette.orange)
            if !compact {
                Text("Não foi possível carregar")
                    .font(.system(.headline, design: .serif))
            }
            Text(message)
                .font(compact ? .footnote : .subheadline)
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
            Button("Tentar novamente") {
                Task { await store.carregar(forcar: true) }
            }
            .buttonStyle(.borderedProminent)
            .tint(Palette.orange)
            .controlSize(compact ? .small : .regular)
        }
        .frame(maxWidth: .infinity)
        .padding(compact ? 12 : 20)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Detalhe da Receita

struct RecipeDetail: View {
    let recipe: Recipe
    @Binding var storedFavorites: String

    private var isFavorite: Bool {
        FavoriteRecipes.decode(storedFavorites).contains(recipe.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                RecipePhoto(recipe: recipe, height: 280)

                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(recipe.subtitle.uppercased())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Palette.orange)
                        Text(recipe.name)
                            .font(.system(.largeTitle, design: .serif).weight(.bold))
                            .foregroundStyle(Palette.ink)
                    }

                    infoChips

                    if !recipe.summary.isEmpty {
                        textoSection(titulo: "Sobre", texto: recipe.summary)
                    }

                    if !recipe.nutrition.isEmpty {
                        textoSection(titulo: "Informação nutricional", texto: recipe.nutrition)
                    }

                    if !recipe.ingredients.isEmpty {
                        ingredientesSection
                    }

                    if !recipe.steps.isEmpty {
                        passosSection
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .foregroundStyle(Palette.ink)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    FavoriteRecipes.toggle(recipe.id, in: &storedFavorites)
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(Palette.orange)
                }
                .accessibilityLabel(isFavorite ? "Remover dos favoritos" : "Salvar nos favoritos")
            }
        }
    }

    @ViewBuilder
    private var infoChips: some View {
        let temTempo = recipe.minutes > 0
        let temPorcoes = recipe.servings > 0

        if temTempo || temPorcoes || !recipe.tags.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if temTempo {
                        chip("clock", "\(recipe.minutes) min")
                    }
                    if temPorcoes {
                        chip(
                            "person.2",
                            "\(recipe.servings) \(recipe.servings == 1 ? "porção" : "porções")"
                        )
                    }
                    ForEach(recipe.tags.indices, id: \.self) { index in
                        chip("tag", recipe.tags[index])
                    }
                }
            }
        }
    }

    private func chip(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(Palette.orange)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Palette.paleOrange, in: Capsule())
    }

    private func textoSection(titulo: String, texto: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(titulo)
            Text(texto)
                .font(.body)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func sectionTitle(_ titulo: String) -> some View {
        Text(titulo)
            .font(.system(.title3, design: .serif).weight(.semibold))
            .foregroundStyle(Palette.ink)
    }

    private var ingredientesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Ingredientes")
            ForEach(recipe.ingredients.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(Palette.orange)
                        .frame(width: 6, height: 6)
                        .padding(.top, 7)
                    Text(recipe.ingredients[index])
                        .font(.body)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var passosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Modo de preparo")
            ForEach(recipe.steps.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Palette.orange, in: Circle())
                    Text(recipe.steps[index])
                        .font(.body)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

// MARK: - Foto da Receita

struct RecipePhoto: View {
    let recipe: Recipe
    var height: CGFloat = 192

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Palette.paleOrange, Palette.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: recipe.icon)
                .font(.system(size: height * 0.28))
                .foregroundStyle(Palette.orange.opacity(0.5))

            if let url = recipe.photoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Color.clear
                    default:
                        ProgressView()
                            .tint(Palette.orange)
                    }
                }
            } else if let asset = recipe.photoAsset, UIImage(named: asset) != nil {
                Image(asset)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipped()
    }
}

