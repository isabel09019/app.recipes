import Foundation

enum Secrets {
    /// Token da integração do Notion. NUNCA deixe esse valor no código.
    nonisolated static var notionToken: String {
        valor("NOTION_TOKEN")
            ?? valor("BEARER_TOKEN")
            ?? plist("NotionToken")
            ?? ""
    }

    /// ID da data source da base `Receitas`. Não é segredo: serve só para o app
    /// saber qual base consultar. Pode ser trocado por variável de ambiente ou
    /// pelo `Secrets.plist`.
    nonisolated static var receitasDataSourceID: String {
        valor("NOTION_RECEITAS_DATA_SOURCE_ID")
            ?? plist("ReceitasDataSourceID")
            ?? "4283b1eb-bdf6-80f8-83a5-000b0b71602c"
    }

    // MARK: - Origens do token

    /// Variáveis de ambiente definidas no scheme do Xcode.
    private nonisolated static func valor(_ chave: String) -> String? {
        guard
            let valor = ProcessInfo.processInfo.environment[chave]?
                .trimmingCharacters(in: .whitespacesAndNewlines),
            !valor.isEmpty
        else { return nil }
        return valor
    }

    /// `Secrets.plist` opcional no bundle (fora do git), com as chaves
    /// `NotionToken` e `ReceitasDataSourceID`.
    private nonisolated static func plist(_ chave: String) -> String? {
        guard
            let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let dicionario = try? PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
            ) as? [String: Any],
            let valor = (dicionario[chave] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines),
            !valor.isEmpty
        else { return nil }
        return valor
    }
}
