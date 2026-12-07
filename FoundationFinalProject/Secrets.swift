//
//  Secrets.swift
//  FoundationFinalProject
//
//  Created by User on 03/12/26.
//


import Foundation

enum Secrets {

    /// Lê o token local configurado no Scheme de execução.
    nonisolated static var notionToken: String? {
        let token = ProcessInfo.processInfo.environment["NOTION_TOKEN"]?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return token?.isEmpty == false ? token : nil
    }

    /// ID da data source da base Receitas no Notion.
    nonisolated static let receitasDataSourceID =
        "410139d6-6571-802d-a1e4-000b5230b0e0"
}
