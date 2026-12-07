import SwiftUI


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
        VStack(alignment: .leading, spacing: 14) {
            RecipePhoto(recipe: recipe)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            if let credit = RecipePhotoCatalog.credit(for: recipe),
               let sourceURL = URL(string: credit.sourceURL),
               let licenseURL = URL(string: credit.licenseURL) {
                HStack(spacing: 5) {
                    Text("Foto:")
                        .foregroundStyle(Palette.muted)
                    Link(credit.author, destination: sourceURL)
                    Text("·")
                        .foregroundStyle(Palette.muted)
                    Link(credit.licenseName, destination: licenseURL)
                }
                .font(.system(size: 12, weight: .medium))
                .tint(Palette.orange)
            }

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(recipe.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Palette.ink)

                    Text("\(recipe.subtitle) • \(recipe.minutes) min • \(recipe.servings == 1 ? "1 porção" : "\(recipe.servings) porções")")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.muted)
                }

                Spacer(minLength: 0)
                FavoriteButton(recipe: recipe)
            }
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
