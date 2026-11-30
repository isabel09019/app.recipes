import Foundation
import Observation

/// Busca as receitas no Notion e entrega os dados prontos para as telas.
@Observable
final class ReceitasStore {
    private(set) var receitas: [Recipe] = []
    private(set) var estaCarregando = false
    private(set) var erro: String?

    private var jaCarregou = false
    private let api = NotionReceitasAPI()

    @MainActor
    func carregar(forcar: Bool = false) async {
        guard forcar || !jaCarregou else { return }

        estaCarregando = true
        erro = nil
        defer { estaCarregando = false }

        do {
            let remotas = try await api.buscarReceitas()
            receitas = remotas.map { $0.recipe }
            jaCarregou = true
        } catch {
            erro = error.localizedDescription
        }
    }
}

// MARK: - ReceitaNotion → Recipe

private extension ReceitaNotion {
    var recipe: Recipe {
        Recipe(
            id: id,
            name: titulo,
            subtitle: categorias.first ?? "Receita",
            minutes: tempoMinutos ?? 0,
            servings: porcoes ?? 0,
            ingredients: Self.linhas(ingredientes),
            steps: Self.linhas(modoPreparo).map(Self.semNumeracao),
            icon: Self.icone(para: categorias),
            tags: categorias,
            summary: descricao,
            nutrition: informacaoNutricional,
            photoURL: imagemURL
        )
    }

    /// Quebra o texto do Notion em linhas e remove marcadores de lista.
    nonisolated static func linhas(_ texto: String) -> [String] {
        texto
            .split(whereSeparator: \.isNewline)
            .map { linha in
                var limpa = String(linha).trimmingCharacters(in: .whitespacesAndNewlines)
                for marcador in ["- ", "• ", "* ", "· "] where limpa.hasPrefix(marcador) {
                    limpa.removeFirst(marcador.count)
                }
                return limpa.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
    }

    /// Remove a numeração que já vem escrita no Notion ("1. ..."), porque a
    /// tela de detalhe desenha os próprios números dos passos.
    nonisolated static func semNumeracao(_ linha: String) -> String {
        guard let primeiroNaoNumero = linha.firstIndex(where: { !$0.isNumber }) else {
            return linha
        }
        let prefixo = linha[linha.startIndex..<primeiroNaoNumero]
        guard !prefixo.isEmpty else { return linha }

        let resto = linha[primeiroNaoNumero...]
        guard resto.hasPrefix(".") || resto.hasPrefix(")") || resto.hasPrefix("-") else {
            return linha
        }
        return String(resto.dropFirst()).trimmingCharacters(in: .whitespaces)
    }

    nonisolated static func chave(_ texto: String) -> String {
        texto
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func icone(para categorias: [String]) -> String {
        let nomes = categorias.map(chave)

        if nomes.contains(where: { $0.contains("cafe") || $0.contains("manha") }) { return "sun.max" }
        if nomes.contains(where: { $0.contains("almoco") }) { return "fork.knife" }
        if nomes.contains(where: { $0.contains("jantar") }) { return "moon.stars" }
        if nomes.contains(where: { $0.contains("lanche") }) { return "carrot" }
        if nomes.contains(where: { $0.contains("sobremesa") || $0.contains("doce") }) { return "birthday.cake" }
        if nomes.contains(where: { $0.contains("bebida") || $0.contains("suco") }) { return "cup.and.saucer" }
        if nomes.contains(where: { $0.contains("salada") }) { return "leaf" }
        if nomes.contains(where: { $0.contains("sopa") }) { return "bowl" }
        if nomes.contains(where: { $0.contains("vegetarian") || $0.contains("vegan") }) { return "leaf.fill" }
        return "fork.knife"
    }
}
