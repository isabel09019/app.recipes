import Foundation

enum Secrets {
    /// Token da integração. Lido só do ambiente para não ir parar no bundle/ipa.
    /// Configure NOTION_TOKEN no scheme do Xcode e desmarque "Shared".
    static var notionToken: String? {
        let bruto = ProcessInfo.processInfo.environment["NOTION_TOKEN"]
            ?? ProcessInfo.processInfo.environment["BEARER_TOKEN"]
        let valor = bruto?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (valor?.isEmpty == false) ? valor : nil
    }

    /// ID da data source da base "Receitas" no Notion. Não é segredo.
    static let receitasDataSourceID = "410139d6-6571-802d-a1e4-000b5230b0e0"
}
