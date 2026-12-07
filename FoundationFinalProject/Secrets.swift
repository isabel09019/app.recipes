import Foundation

enum Secrets {
    /// Token lido apenas do ambiente de execução (scheme local, não compartilhado).
    /// Nunca embutir no bundle: builds distribuídos precisam de proxy/serverless.
    static var notionToken: String? {
        let valor = ProcessInfo.processInfo.environment["NOTION_TOKEN"]?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return valor?.isEmpty == false ? valor : nil
    }

    /// ID da data source da base Receitas no Notion (não é segredo).
    static let receitasDataSourceID = "410139d6-6571-802d-a1e4-000b5230b0e0"
}
