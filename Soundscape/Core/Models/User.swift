//
//  User.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let email: String
    let avatar: String?
    let createdAt: Date
    
    init(id: UUID = UUID(), name: String, email: String, avatar: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.avatar = avatar
        self.createdAt = createdAt
    }
}

// MARK: - Sample Data
extension User {
    static let sampleUsers: [User] = [
        User(name: "John Doe", email: "john@example.com", avatar: "person.circle.fill"),
        User(name: "Jane Smith", email: "jane@example.com", avatar: "person.circle.fill"),
        User(name: "Bob Johnson", email: "bob@example.com", avatar: "person.circle.fill")
    ]
}
