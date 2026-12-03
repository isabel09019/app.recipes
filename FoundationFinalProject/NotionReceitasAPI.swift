import Foundation

struct ReceitaNotion: Sendable {
    let id, titulo, descricao, nutricao, ingredientes, preparo: String
    let categorias: [String]
    let tempo, porcoes: Int?
    let imagemURL: URL?
}

enum ErroNotion: LocalizedError {
    case tokenAusente
    case http(Int, String)
    case respostaInvalida
    
    var errorDescription: String? {
        switch self {
        case .tokenAusente:
            "NOTION_TOKEN não configurado. Defina no scheme do Xcode e desmarque \"Shared\"."
        case .http(let s, let m):
            "Erro do Notion (\(s)): \(m)"
        case .respostaInvalida:
            "Resposta inválida do Notion."
        }
    }
}

actor NotionReceitasAPI {
    private let token: String
    private let dataSourceID: String
    private let session: URLSession
    
    init(token: String? = Secrets.notionToken,
         dataSourceID: String = Secrets.receitasDataSourceID,
         session: URLSession = .shared) throws {
        guard let token, !token.isEmpty else { throw ErroNotion.tokenAusente }
        self.token = token
        self.dataSourceID = dataSourceID
        self.session = session
    }
    
    func buscarReceitas() async throws -> [ReceitaNotion] {
        var receitas: [ReceitaNotion] = []
        var cursor: String?
        repeat {
            var body: [String: Any] = ["page_size": 100]
            if let cursor { body["start_cursor"] = cursor }
            let json = try await post("data_sources/\(dataSourceID)/query", body: body)
            let paginas = json["results"] as? [[String: Any]] ?? []
            receitas += paginas.compactMap(converter)
            cursor = (json["has_more"] as? Bool == true) ? json["next_cursor"] as? String : nil
        } while cursor != nil
        return receitas
    }
    
    private func post(_ path: String, body: [String: Any]) async throws -> [String: Any] {
        var req = URLRequest(url: URL(string: "https://api.notion.com/v1/" + path)!)
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("2026-03-11", forHTTPHeaderField: "Notion-Version")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, resp) = try await session.data(for: req)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        guard (200..<300).contains(status) else {
            throw ErroNotion.http(status, json?["message"] as? String ?? "erro")
        }
        guard let json else { throw ErroNotion.respostaInvalida }
        return json
    }
    
    private func converter(_ pagina: [String: Any]) -> ReceitaNotion? {
        guard let id = pagina["id"] as? String,
              let p = pagina["properties"] as? [String: Any] else { return nil }
        let titulo = texto(p["Nome"])
        guard !titulo.isEmpty else { return nil }
        let cats = selecao(p["Categorias"]); let cat = cats.isEmpty ? selecao(p["Categoria"]) : cats
        return ReceitaNotion(
            id: id, titulo: titulo,
            descricao: texto(p["Descrição"]),
            nutricao: texto(p["Informação nutricional"]),
            ingredientes: texto(p["Ingredientes"]),
            preparo: texto(p["Modo de preparo"]),
            categorias: cat,
            tempo: (p["Tempo (min)"] as? [String: Any])?["number"].flatMap { int($0) },
            porcoes: (p["Porções"] as? [String: Any])?["number"].flatMap { int($0) },
            imagemURL: imagem(p["Imagem"])
        )
    }
    
    private func texto(_ prop: Any?) -> String {
        let d = prop as? [String: Any]
        let itens = (d?["title"] ?? d?["rich_text"]) as? [[String: Any]] ?? []
        return itens.compactMap { $0["plain_text"] as? String }.joined()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func selecao(_ prop: Any?) -> [String] {
        let d = prop as? [String: Any]
        if let ms = d?["multi_select"] as? [[String: Any]] { return ms.compactMap { $0["name"] as? String } }
        if let s = (d?["select"] as? [String: Any])?["name"] as? String { return [s] }
        return []
    }
    
    private func imagem(_ prop: Any?) -> URL? {
        let arquivos = (prop as? [String: Any])?["files"] as? [[String: Any]] ?? []
        for f in arquivos {
            let url = (f["file"] as? [String: Any])?["url"] as? String
            ?? (f["external"] as? [String: Any])?["url"] as? String
            if let url, let u = URL(string: url) { return u }
        }
        return nil
    }
    
    private func int(_ v: Any) -> Int? {
        if let i = v as? Int { return i }
        if let d = v as? Double { return Int(d.rounded()) }
        return nil
    }
}
