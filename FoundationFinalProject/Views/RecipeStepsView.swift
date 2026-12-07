import SwiftUI

struct RecipeStepsView: View {

    let recipe: Recipe

    @Environment(\.dismiss) private var dismiss

    @State private var index = 0
    @State private var showIngredients = false

    private var steps: [RecipeStep] {
        if !recipe.detailedSteps.isEmpty {
            return recipe.detailedSteps
        }

        return recipe.steps.enumerated().map { offset, text in
            RecipeStep(
                id: "\(recipe.id)-\(offset)",
                title: "Etapa \(offset + 1)",
                text: text,
                minutes: nil
            )
        }
    }

    private var currentStep: RecipeStep? {
        guard steps.indices.contains(index) else {
            return nil
        }
        return steps[index]
    }

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(index + 1) / Double(steps.count)
    }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            if let step = currentStep {
                stepView(step)
            } else {
                emptyView
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showIngredients) {
            ingredientsSheet
        }
    }

    private func stepView(_ step: RecipeStep) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    Text(step.title)
                        .font(.system(size: 13, weight: .bold))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(Palette.orange)

                    if let assetName = RecipeStepPhotoCatalog.assetName(
                        for: recipe,
                        stepIndex: index,
                        stepText: step.text
                    ) {
                        stepPhoto(assetName: assetName)
                    }

                    Text(step.text)
                        .font(.system(size: 20, weight: .medium))
                        .lineSpacing(5)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)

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
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 20)
            }
            .id(step.id)

            footer
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private func stepPhoto(assetName: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(assetName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .accessibilityLabel("Fotografia do preparo desta etapa")

            if let credit = RecipeStepPhotoCatalog.credit(forAssetName: assetName) {
                HStack(spacing: 5) {
                    Text("Foto: \(credit.author)")
                        .foregroundStyle(Palette.muted)
                    Text("·")
                        .foregroundStyle(Palette.muted)
                    if let licenseURL = URL(string: credit.licenseURL) {
                        Link(credit.licenseName, destination: licenseURL)
                    } else {
                        Text(credit.licenseName)
                    }
                    if let sourceURL = URL(string: credit.sourceURL) {
                        Link("Origem", destination: sourceURL)
                    }
                }
                .font(.system(size: 11, weight: .medium))
                .tint(Palette.orange)
                .lineLimit(2)
            }
        }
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

    private var footer: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) {
                    index -= 1
                }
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
                    withAnimation(.snappy) {
                        index += 1
                    }
                } else {
                    dismiss()
                }
            } label: {
                Text(index == steps.count - 1 ? "Finalizar" : "Próximo")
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

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet")
                .font(.system(size: 32))
                .foregroundStyle(Palette.orange)

            Text("Sem passos cadastrados")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.ink)

            Button("Voltar") {
                dismiss()
            }
            .foregroundStyle(Palette.orange)
        }
    }

    private var ingredientsSheet: some View {
        NavigationStack {
            List(recipe.ingredients, id: \.self) { ingredient in
                HStack(spacing: 12) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(Palette.orange)

                    Text(ingredient)
                        .font(.system(size: 16))
                        .foregroundStyle(Palette.ink)
                }
                .listRowBackground(Palette.paper)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.background)
            .navigationTitle("Ingredientes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Pronto") {
                        showIngredients = false
                    }
                    .foregroundStyle(Palette.orange)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
