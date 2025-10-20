//
//  User.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    let email: String
    let createdAt: Date
    
    init(id: UUID = UUID(), email: String, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.createdAt = createdAt
    }
}
