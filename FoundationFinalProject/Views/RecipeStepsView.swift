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

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        return Double(index + 1) / Double(steps.count)
    }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            if steps.isEmpty {
                emptyView
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    header

                    TabView(selection: $index) {
                        ForEach(steps.indices, id: \.self) { stepIndex in
                            stepPage(steps[stepIndex], at: stepIndex)
                                .tag(stepIndex)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .accessibilityLabel("Etapas de preparo")

                    footer
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 8)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showIngredients) {
            ingredientsSheet
        }
    }

    private func stepPage(_ step: RecipeStep, at stepIndex: Int) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 8) {
                    Text("ETAPA \(stepIndex + 1)")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1.2)
                        .foregroundStyle(Palette.orange)

                    if let minutes = step.minutes, minutes > 0 {
                        Text("· \(minutes) min")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Palette.muted)
                    }
                }

                Text(stepHeading(for: step))
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)

                if let assetName = RecipeStepPhotoCatalog.assetName(
                    for: recipe,
                    stepIndex: stepIndex,
                    stepText: step.text
                ) {
                    stepPhoto(assetName: assetName)
                }

                Text(step.text)
                    .font(.system(size: 18, weight: .regular))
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
                .padding(.bottom, 18)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 18)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Etapa \(stepIndex + 1): \(stepHeading(for: step))")
    }

    private func stepHeading(for step: RecipeStep) -> String {
        let providedTitle = step.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !providedTitle.isEmpty && !providedTitle.localizedLowercase.hasPrefix("etapa") {
            return providedTitle
        }

        let normalizedText = step.text.folding(
            options: [.diacriticInsensitive, .caseInsensitive],
            locale: .current
        )

        if normalizedText.contains("separe os ingredientes") { return "Separe os ingredientes" }
        if normalizedText.contains("deixe de molho") { return "Deixe de molho" }
        if normalizedText.contains("preaqueca") { return "Prepare o forno" }
        if normalizedText.contains("tempere") { return "Tempere e reserve" }
        if normalizedText.contains("pique") || normalizedText.contains("corte") { return "Prepare os ingredientes" }
        if normalizedText.contains("bata") { return "Bata até ficar homogêneo" }
        if normalizedText.contains("refogue") { return "Refogue os temperos" }
        if normalizedText.contains("salteie") { return "Salteie os legumes" }
        if normalizedText.contains("grelhe") { return "Grelhe até dourar" }
        if normalizedText.contains("modele") { return "Modele os bolinhos" }
        if normalizedText.contains("recheie") { return "Recheie e monte" }
        if normalizedText.contains("asse") || normalizedText.contains("leve ao forno") { return "Leve ao forno" }
        if normalizedText.contains("cozinhe") { return "Cozinhe até ficar macio" }
        if normalizedText.contains("misture") { return "Misture os ingredientes" }
        if normalizedText.contains("junte") || normalizedText.contains("acrescente") || normalizedText.contains("adicione") {
            return "Incorpore os ingredientes"
        }
        if normalizedText.contains("tampe") || normalizedText.contains("geladeira") { return "Deixe na geladeira" }
        if normalizedText.contains("sirva") { return "Finalize e sirva" }
        if normalizedText.contains("espere amornar") { return "Deixe amornar" }
        if normalizedText.contains("transfira") { return "Transfira para a forma" }
        if normalizedText.contains("distribua") || normalizedText.contains("espalhe") { return "Monte as camadas" }

        let firstSentence = step.text.split(separator: ".", maxSplits: 1).first.map(String.init) ?? step.text
        let trimmed = firstSentence.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Siga esta etapa" }
        if trimmed.count <= 54 { return trimmed }
        return String(trimmed.prefix(51)).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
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
                .accessibilityLabel("Fotografia ilustrativa do preparo desta etapa")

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
                .accessibilityLabel("Fechar modo de preparo")

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Passo \(index + 1) de \(steps.count)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.muted)
                        .monospacedDigit()
                    Text(recipe.name)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Palette.paleOrange)

                    Capsule()
                        .fill(Palette.orange)
                        .frame(width: max(8, geometry.size.width * progress))
                        .animation(.snappy, value: index)
                }
            }
            .frame(height: 8)
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Button {
                guard index > 0 else { return }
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
        .padding(.top, 8)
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
