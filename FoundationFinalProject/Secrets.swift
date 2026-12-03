//
//  Secrets.swift
//  FoundationFinalProject
//
//  Created by User on 03/12/26.
//


import Foundation

enum Secrets {

    /// Token da integração, obtido do ambiente.
    /// Configure NOTION_TOKEN no Scheme do Xcode.

    nonisolated static var notionToken: String? {
        let bruto = ProcessInfo.processInfo.environment["NOTION_TOKEN"]
            ?? ProcessInfo.processInfo.environment["BEARER_TOKEN"]

        let valor = bruto?.trimmingCharacters(in: .whitespacesAndNewlines)

        return (valor?.isEmpty == false) ? valor : nil
    }

    /// ID da data source da base Receitas no Notion.
    nonisolated static let receitasDataSourceID =
        "410139d6-6571-802d-a1e4-000b5230b0e0"
}
