import Foundation
import Observation

@Observable
final class ReceitasStore {
    private(set) var receitas: [Recipe] = []
    private(set) var salvas: [Recipe] = []
    private(set) var estaCarregando = false
    private(set) var erro: String?
    private(set) var erroSalvas: String?
    private var jaCarregou = false

    init() {
        do {
            salvas = try SalvosStore.carregar().filter(RecipeAppVisibility.isVisible)
        } catch {
            erroSalvas = "Não foi possível ler as receitas salvas: \(error.localizedDescription)"
        }
    }

    @MainActor
    func carregar(forcar: Bool = false) async {
        guard forcar || !jaCarregou else { return }
        estaCarregando = true; erro = nil
        defer { estaCarregando = false }
        do {
            let api = try NotionReceitasAPI()
            receitas = try await api.buscarReceitas()
                .map(\.recipe)
                .filter(RecipeAppVisibility.isVisible)
            jaCarregou = true
        } catch {
            erro = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    @MainActor
    func estaSalva(_ id: String) -> Bool {
        salvas.contains { $0.id == id }
    }

    @MainActor
    func alternarSalva(_ recipe: Recipe) {
        guard RecipeAppVisibility.isVisible(recipe) else { return }
        var novas = salvas
        if let indice = novas.firstIndex(where: { $0.id == recipe.id }) {
            novas.remove(at: indice)
        } else {
            novas.insert(recipe, at: 0)
        }
        do {
            try SalvosStore.salvar(novas)
            salvas = novas
            erroSalvas = nil
        } catch {
            erroSalvas = "Não foi possível atualizar as salvas: \(error.localizedDescription)"
        }
    }
}

private enum RecipeAppVisibility {
    private static let hiddenNotionIDs: Set<String> = [
        "42a139d6-6571-80a9-8243-dfe053d14733" // Pé de galinha: ocultada apenas no app.
    ]

    static func isVisible(_ recipe: Recipe) -> Bool {
        !hiddenNotionIDs.contains(recipe.id)
    }
}

private enum SalvosStore {
    private static let url: URL = {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("salvas.json")
    }()

    static func carregar() throws -> [Recipe] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        return try JSONDecoder().decode([Recipe].self, from: Data(contentsOf: url))
    }

    static func salvar(_ receitas: [Recipe]) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let dados = try JSONEncoder().encode(receitas)
        try dados.write(to: url, options: [.atomic, .completeFileProtection])
    }
}

private extension ReceitaNotion {
    var recipe: Recipe {
        Recipe(
            id: id, name: titulo, subtitle: categorias.first ?? "Receita",
            minutes: tempo ?? 0, servings: porcoes ?? 0,
            ingredients: linhas(ingredientes),
            steps: linhas(preparo).map { $0.replacingOccurrences(of: #"^\d+[.)\-]\s*"#, with: "", options: .regularExpression) },
            icon: icone(categorias), categories: categorias,
            summary: descricao, nutrition: nutricao, photoURL: imagemURL
        )
    }

    func linhas(_ texto: String) -> [String] {
        texto.split(whereSeparator: \.isNewline).map {
            $0.trimmingCharacters(in: .whitespaces)
                .replacingOccurrences(of: #"^[-•*·]\s*"#, with: "", options: .regularExpression)
        }.filter { !$0.isEmpty }
    }

    func icone(_ categorias: [String]) -> String {
        let normalizadas = categorias.map {
            $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        }
        if normalizadas.contains(where: { $0.contains("cafe") || $0.contains("manha") }) { return "sun.max" }
        if normalizadas.contains(where: { $0.contains("almoco") }) { return "fork.knife" }
        if normalizadas.contains(where: { $0.contains("jantar") }) { return "moon.stars" }
        if normalizadas.contains(where: { $0.contains("lanche") }) { return "carrot" }
        if normalizadas.contains(where: { $0.contains("sobremesa") || $0.contains("doce") }) { return "birthday.cake" }
        if normalizadas.contains(where: { $0.contains("bebida") || $0.contains("suco") }) { return "cup.and.saucer" }
        if normalizadas.contains(where: { $0.contains("salada") || $0.contains("vegetar") || $0.contains("vegan") }) { return "leaf" }
        return "fork.knife"
    }
}
