import Foundation
import Observation

@Observable
final class ReceitasStore {
    private(set) var receitas: [Recipe] = []
    private(set) var estaCarregando = false
    private(set) var erro: String?
    private var jaCarregou = false

    @MainActor
    func carregar(forcar: Bool = false) async {
        guard forcar || !jaCarregou else { return }
        estaCarregando = true; erro = nil
        defer { estaCarregando = false }
        do {
            let api = try NotionReceitasAPI()
            receitas = try await api.buscarReceitas().map { Recipe($0.recipe) }
            jaCarregou = true
        } catch {
            erro = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}

private extension ReceitaNotion {
    var recipe: Receita {
        Receita(
            id: id, name: titulo, subtitle: categorias.first ?? "Receita",
            minutes: tempo ?? 0, servings: porcoes ?? 0,
            ingredients: linhas(ingredientes),
            steps: linhas(preparo).map { $0.replacingOccurrences(of: #"^\d+[.)\-]\s*"#, with: "", options: .regularExpression) },
            icon: icone(categorias), tags: categorias,
            summary: descricao, nutrition: nutricao, photoURL: imagemURL
        )
    }

    func linhas(_ t: String) -> [String] {
        t.split(whereSeparator: \.isNewline).map {
            $0.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: #"^[-•*·]\s*"#, with: "", options: .regularExpression)
        }.filter { !$0.isEmpty }
    }

    func icone(_ cats: [String]) -> String {
        let c = cats.map { $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current) }
        if c.contains(where: { $0.contains("cafe") || $0.contains("manha") }) { return "sun.max" }
        if c.contains(where: { $0.contains("almoco") }) { return "fork.knife" }
        if c.contains(where: { $0.contains("jantar") }) { return "moon.stars" }
        if c.contains(where: { $0.contains("lanche") }) { return "carrot" }
        if c.contains(where: { $0.contains("sobremesa") || $0.contains("doce") }) { return "birthday.cake" }
        if c.contains(where: { $0.contains("bebida") || $0.contains("suco") }) { return "cup.and.saucer" }
        if c.contains(where: { $0.contains("salada") || $0.contains("vegetar") || $0.contains("vegan") }) { return "leaf" }
        return "fork.knife"
    }
}
