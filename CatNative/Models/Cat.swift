//
//  Cat.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

struct Cat: Identifiable, Codable {
    let id: UUID
    let name: String
    let userId: UUID
    let createdAt: Date
    let databaseId: Int? // Store the actual database ID for updates/deletes
    
    init(id: UUID = UUID(), name: String, userId: UUID, createdAt: Date = Date(), databaseId: Int? = nil) {
        self.id = id
        self.name = name
        self.userId = userId
        self.createdAt = createdAt
        self.databaseId = databaseId
    }
}
