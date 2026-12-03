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

struct RecipeDetailView: View {
    let recipe: Recipe

    @State private var showSteps = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                header

                Button {
                    showSteps = true
                } label: {
                    Label("Passo a passo", systemImage: "play.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Palette.orange, in: RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(.plain)

                section(title: "Ingredientes") {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(recipe.ingredients, id: \.self) { ingredient in
                            HStack(alignment: .top, spacing: 10) {
                                Circle()
                                    .fill(Palette.orange)
                                    .frame(width: 7, height: 7)
                                    .padding(.top, 7)

                                Text(ingredient)
                                    .font(.system(size: 16))
                                    .foregroundStyle(Palette.ink)
                            }
                        }
                    }
                }

                section(title: "Modo de preparo") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(recipe.steps.enumerated()), id: \.offset) { offset, text in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(offset + 1)")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Palette.orange)
                                    .frame(width: 28, height: 28)
                                    .background(Palette.paleOrange, in: Circle())

                                Text(text)
                                    .font(.system(size: 16))
                                    .foregroundStyle(Palette.ink)
                                    .padding(.top, 4)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Palette.background)
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showSteps) {
            RecipeStepsView(recipe: recipe)
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Image(systemName: recipe.icon)
                .font(.system(size: 28))
                .foregroundStyle(Palette.orange)
                .frame(width: 68, height: 68)
                .background(Palette.paleOrange, in: RoundedRectangle(cornerRadius: 20))

            VStack(alignment: .leading, spacing: 5) {
                Text(recipe.name)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Palette.ink)

                Text("\(recipe.subtitle) • \(recipe.minutes) min • \(recipe.servings == 1 ? "1 porção" : "\(recipe.servings) porções")")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.muted)
            }

            Spacer()
        }
        .padding(16)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
    }

    private func section<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.ink)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 22))
    }
}


struct RecipeStepsView: View {
    let recipe: Recipe

    @Environment(\.dismiss) private var dismiss

    @State private var index = 0
    @State private var finished = false
    @State private var showIngredients = false
    @State private var checkedIngredients: Set<String> = []
    @State private var secondsLeft = 0
    @State private var isRunning = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var steps: [RecipeStep] {
        if !recipe.detailedSteps.isEmpty {
            return recipe.detailedSteps
        }

        return recipe.steps.enumerated().map { offset, text in
            RecipeStep(
                id: "\(recipe.id)-\(offset)",
                title: "Passo \(offset + 1)",
                text: text,
                minutes: nil
            )
        }
    }

    private var currentStep: RecipeStep? {
        guard steps.indices.contains(index) else { return nil }
        return steps[index]
    }

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(index + 1) / Double(steps.count)
    }

    private var timeText: String {
        let total = secondsLeft
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            if finished {
                completionView
            } else if let step = currentStep {
                stepView(step)
            } else {
                emptyView
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { resetTimer() }
        .onChange(of: index) { _, _ in resetTimer() }
        .onReceive(ticker) { _ in tick() }
        .sheet(isPresented: $showIngredients) {
            ingredientsSheet
        }
    }

    private func stepView(_ step: RecipeStep) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            Spacer(minLength: 24)

            VStack(alignment: .leading, spacing: 16) {
                Text(step.title)
                    .font(.system(size: 13, weight: .bold))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Palette.orange)

                Text(step.text)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)

                if let minutes = step.minutes {
                    timerRow(minutes: minutes)
                        .padding(.top, 4)
                }

                Button {
                    showIngredients = true
                } label: {
                    Label("Ver ingredientes", systemImage: "list.bullet")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.orange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Palette.paleOrange, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }

            Spacer()

            footer
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var header: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Palette.orange)
                        .frame(width: 38, height: 38)
                        .background(Palette.paleOrange, in: Circle())
                }
                .buttonStyle(.plain)

                Spacer()

                Text("Passo \(index + 1) de \(steps.count)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.muted)
                    .monospacedDigit()
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Palette.paleOrange)

                    Capsule()
                        .fill(Palette.orange)
                        .frame(width: max(8, geometry.size.width * progress))
                        .animation(.snappy, value: progress)
                }
            }
            .frame(height: 8)
        }
    }

    private func timerRow(minutes: Int) -> some View {
        HStack(spacing: 14) {
            Button {
                if secondsLeft == 0 {
                    secondsLeft = minutes * 60
                }
                isRunning.toggle()
            } label: {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Palette.orange)
                    .frame(width: 40, height: 40)
                    .background(Palette.paper, in: Circle())
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(timeText)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .monospacedDigit()

                Text(isRunning ? "Timer rodando" : "Tempo do passo")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)
            }

            Spacer()
        }
        .padding(10)
        .background(Palette.paleOrange, in: RoundedRectangle(cornerRadius: 20))
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) { index -= 1 }
            } label: {
                Text("Voltar")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(index == 0 ? Palette.muted : Palette.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Palette.paper, in: RoundedRectangle(cornerRadius: 18))
            }
            .buttonStyle(.plain)
            .disabled(index == 0)
            .opacity(index == 0 ? 0.5 : 1)

            Button {
                if index < steps.count - 1 {
                    withAnimation(.snappy) { index += 1 }
                } else {
                    withAnimation(.snappy) { finished = true }
                }
            } label: {
                Text(index == steps.count - 1 ? "Concluir" : "Próximo")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Palette.orange, in: RoundedRectangle(cornerRadius: 18))
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 8)
    }

    private var completionView: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: "checkmark")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 88, height: 88)
                .background(Palette.orange, in: Circle())

            Text("Preparo concluído")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Palette.ink)

            Text("\(recipe.name) está pronta. Bom apetite!")
                .font(.system(size: 16))
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                dismiss()
            } label: {
                Text("Voltar para receitas")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Palette.orange, in: RoundedRectangle(cornerRadius: 18))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet")
                .font(.system(size: 32))
                .foregroundStyle(Palette.orange)

            Text("Sem passos cadastrados")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.ink)

            Button("Voltar") { dismiss() }
                .foregroundStyle(Palette.orange)
        }
    }

    private var ingredientsSheet: some View {
        NavigationStack {
            List(recipe.ingredients, id: \.self) { ingredient in
                Button {
                    if checkedIngredients.contains(ingredient) {
                        checkedIngredients.remove(ingredient)
                    } else {
                        checkedIngredients.insert(ingredient)
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: checkedIngredients.contains(ingredient) ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundStyle(Palette.orange)

                        Text(ingredient)
                            .font(.system(size: 16))
                            .foregroundStyle(Palette.ink)
                            .strikethrough(checkedIngredients.contains(ingredient))

                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                .listRowBackground(Palette.paper)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.background)
            .navigationTitle("Ingredientes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Pronto") { showIngredients = false }
                        .foregroundStyle(Palette.orange)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func resetTimer() {
        isRunning = false
        secondsLeft = (currentStep?.minutes ?? 0) * 60
    }

    private func tick() {
        guard isRunning, secondsLeft > 0 else { return }
        secondsLeft -= 1

        if secondsLeft == 0 {
            isRunning = false
        }
    }
}


#Preview {
    RecipeHome()
}
