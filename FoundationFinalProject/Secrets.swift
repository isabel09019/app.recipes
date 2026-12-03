//
//  Secrets.swift
//  FoundationFinalProject
//
//  Created by User on 03/12/26.
//


import Foundation

enum Secrets {

    /// O valor do Scheme prevalece; o fallback atende a execução local de Debug.

    nonisolated static var notionToken: String? {
        let ambiente = ProcessInfo.processInfo.environment["NOTION_TOKEN"]
            ?? ProcessInfo.processInfo.environment["BEARER_TOKEN"]
#if DEBUG
        let bruto = ambiente ?? "ntn_m5265319281aX3MQ7jRhs9iWg2pbOmx45Tcsiwdp6Yhezd"
#else
        let bruto = ambiente
#endif

        let valor = bruto?.trimmingCharacters(in: .whitespacesAndNewlines)

        return (valor?.isEmpty == false) ? valor : nil
    }

    /// ID da data source da base Receitas no Notion.
    nonisolated static let receitasDataSourceID =
        "410139d6-6571-802d-a1e4-000b5230b0e0"
}
