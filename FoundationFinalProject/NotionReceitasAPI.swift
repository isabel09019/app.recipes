import Foundation

/// Uma receita como ela vem da base `Receitas` do Notion, já normalizada.
struct ReceitaNotion: Sendable, Identifiable {
    let id: String
    let titulo: String
    let descricao: String
    let informacaoNutricional: String
    let ingredientes: String
    let modoPreparo: String
    let categorias: [String]
    let tempoMinutos: Int?
    let porcoes: Int?
    let imagemURL: URL?
}

/// Erros de conexão com o Notion, com mensagens prontas para aparecer na tela.
enum ErroNotion: LocalizedError {
    case tokenAusente
    case dataSourceNaoEncontrada
    case respostaInvalida
    case http(Int, String)

    var errorDescription: String? {
        switch self {
        case .tokenAusente:
            return "Nenhum token do Notion foi configurado. Defina a variável de ambiente NOTION_TOKEN no scheme do Xcode."
        case .dataSourceNaoEncontrada:
            return "A base \"Receitas\" não foi encontrada. Confira se ela está conectada à integração do Notion."
        case .respostaInvalida:
            return "O Notion respondeu em um formato inesperado."
        case .http(let status, let mensagem):
            return "O Notion retornou um erro (\(status)): \(mensagem)"
        }
    }
}

/// Cliente REST da API do Notion usando o modelo novo de `data_sources`.
actor NotionReceitasAPI {
    private let token: String
    private let dataSourceID: String
    private let session: URLSession
    private let apiVersion = "2026-03-11"
    /// Título da base no Notion, usado quando nenhum ID é informado.
    private let tituloDaBase = "Receitas"

    init(
        token: String = Secrets.notionToken,
        dataSourceID: String = Secrets.receitasDataSourceID,
        session: URLSession = .shared
    ) {
        self.token = token
        self.dataSourceID = dataSourceID
        self.session = session
    }

    /// Busca todas as receitas, paginando até o fim da base.
    func buscarReceitas() async throws -> [ReceitaNotion] {
        guard !token.isEmpty else { throw ErroNotion.tokenAusente }

        let sourceID = try await resolverDataSourceID()
        var receitas: [ReceitaNotion] = []
        var cursor: String?

        repeat {
            var corpo: [String: Any] = ["page_size": 100]
            if let cursor { corpo["start_cursor"] = cursor }

            let json = try await requisicao(
                "data_sources/\(sourceID)/query",
                method: "POST",
                body: corpo
            )

            let paginas = json["results"] as? [[String: Any]] ?? []
            receitas.append(contentsOf: paginas.compactMap(converter))

            cursor = (json["has_more"] as? Bool) == true
                ? json["next_cursor"] as? String
                : nil
        } while cursor != nil

        return receitas
    }

    // MARK: - Descoberta da base

    private func resolverDataSourceID() async throws -> String {
        if !dataSourceID.isEmpty { return dataSourceID }

        let filtro: [String: Any] = [
            "query": tituloDaBase,
            "filter": ["property": "object", "value": "data_source"],
            "page_size": 100
        ]
        let json = try await requisicao("search", method: "POST", body: filtro)
        let resultados = json["results"] as? [[String: Any]] ?? []

        let encontrados = resultados.compactMap { item -> (String, String)? in
            guard
                item["object"] as? String == "data_source",
                let id = item["id"] as? String
            else { return nil }
            let titulo = (item["title"] as? [[String: Any]] ?? [])
                .compactMap { $0["plain_text"] as? String }
                .joined()
            return (id, titulo)
        }

        if let exata = encontrados.first(where: {
            $0.1.compare(tituloDaBase, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }) {
            return exata.0
        }
        if let primeira = encontrados.first { return primeira.0 }

        throw ErroNotion.dataSourceNaoEncontrada
    }

    // MARK: - Rede

    private func requisicao(
        _ caminho: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> [String: Any] {
        guard let url = URL(string: "https://api.notion.com/v1/" + caminho) else {
            throw ErroNotion.respostaInvalida
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 30
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(apiVersion, forHTTPHeaderField: "Notion-Version")

        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw ErroNotion.respostaInvalida
        }

        guard (200..<300).contains(http.statusCode) else {
            let texto = String(data: data, encoding: .utf8) ?? ""
            let mensagem = (try? JSONSerialization.jsonObject(with: data))
                .flatMap { ($0 as? [String: Any])?["message"] as? String }
                ?? texto
            throw ErroNotion.http(http.statusCode, mensagem)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ErroNotion.respostaInvalida
        }
        return json
    }

    // MARK: - Conversão das propriedades

    private func converter(_ pagina: [String: Any]) -> ReceitaNotion? {
        guard
            let id = pagina["id"] as? String,
            let propriedades = pagina["properties"] as? [String: Any]
        else { return nil }

        let titulo = texto(propriedades["Nome"])
        guard !titulo.isEmpty else { return nil }

        return ReceitaNotion(
            id: id,
            titulo: titulo,
            descricao: texto(propriedades["Descrição"]),
            informacaoNutricional: texto(propriedades["Informação nutricional"]),
            ingredientes: texto(propriedades["Ingredientes"]),
            modoPreparo: texto(propriedades["Modo de preparo"]),
            categorias: multiSelecao(propriedades["Categoria"]),
            tempoMinutos: numero(propriedades["Tempo (min)"]).map { Int($0.rounded()) },
            porcoes: numero(propriedades["Porções"]).map { Int($0.rounded()) },
            imagemURL: primeiraImagem(propriedades["Imagem"])
        )
    }

    /// Junta todos os trechos de um campo de título ou rich text.
    private func texto(_ propriedade: Any?) -> String {
        guard let propriedade = propriedade as? [String: Any] else { return "" }

        let itens = (propriedade["title"] as? [[String: Any]])
            ?? (propriedade["rich_text"] as? [[String: Any]])
            ?? []

        return itens.compactMap { item -> String? in
            if let plano = item["plain_text"] as? String { return plano }
            return (item["text"] as? [String: Any])?["content"] as? String
        }
        .joined()
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func numero(_ propriedade: Any?) -> Double? {
        guard let propriedade = propriedade as? [String: Any] else { return nil }
        if let valor = propriedade["number"] as? Double { return valor }
        if let valor = propriedade["number"] as? Int { return Double(valor) }
        if let valor = propriedade["number"] as? NSNumber { return valor.doubleValue }
        return nil
    }

    private func multiSelecao(_ propriedade: Any?) -> [String] {
        guard let propriedade = propriedade as? [String: Any] else { return [] }

        if let opcoes = propriedade["multi_select"] as? [[String: Any]] {
            return opcoes.compactMap { $0["name"] as? String }
        }
        if let opcao = propriedade["select"] as? [String: Any],
           let nome = opcao["name"] as? String {
            return [nome]
        }
        return []
    }

    /// Aceita tanto arquivos enviados ao Notion (`file`) quanto links (`external`).
    private func primeiraImagem(_ propriedade: Any?) -> URL? {
        guard
            let propriedade = propriedade as? [String: Any],
            let arquivos = propriedade["files"] as? [[String: Any]]
        else { return nil }

        for arquivo in arquivos {
            let detalhe = (arquivo["file"] as? [String: Any])
                ?? (arquivo["external"] as? [String: Any])
            if let texto = detalhe?["url"] as? String,
               let url = URL(string: texto) {
                return url
            }
        }
        return nil
    }
}
