//
//  UserService.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

protocol UserService {
    func fetchUsers() async throws -> [User]
    func fetchUser(by id: UUID) async throws -> User
    func createUser(name: String, email: String) async throws -> User
    func updateUser(id: UUID, name: String?, email: String?) async throws -> User
    func deleteUser(id: UUID) async throws -> Void
}

final class UserServiceImpl: UserService {
    private let api: APIHandling
    
    init(api: APIHandling) {
        self.api = api
    }
    
    func fetchUsers() async throws -> [User] {
        try await api.request(UserAPI.getUsers, as: [User].self)
    }
    
    func fetchUser(by id: UUID) async throws -> User {
        try await api.request(UserAPI.getUser(id: id), as: User.self)
    }
    
    func createUser(name: String, email: String) async throws -> User {
        try await api.request(UserAPI.createUser(name: name, email: email), as: User.self)
    }
    
    func updateUser(id: UUID, name: String?, email: String?) async throws -> User {
        try await api.request(UserAPI.updateUser(id: id, name: name, email: email), as: User.self)
    }
    
    func deleteUser(id: UUID) async throws -> Void {
        _ = try await api.request(UserAPI.deleteUser(id: id))
    }
}

// MARK: - Mock User Service for Testing
final class MockUserService: UserService {
    private let users: [User]
    private let shouldFail: Bool
    private let error: APIError
    
    init(users: [User] = User.sampleUsers, shouldFail: Bool = false, error: APIError = .unknown(NSError())) {
        self.users = users
        self.shouldFail = shouldFail
        self.error = error
    }
    
    func fetchUsers() async throws -> [User] {
        if shouldFail {
            throw error
        }
        return users
    }
    
    func fetchUser(by id: UUID) async throws -> User {
        if shouldFail {
            throw error
        }
        guard let user = users.first(where: { $0.id == id }) else {
            throw APIError.notFound
        }
        return user
    }
    
    func createUser(name: String, email: String) async throws -> User {
        if shouldFail {
            throw error
        }
        return User(name: name, email: email)
    }
    
    func updateUser(id: UUID, name: String?, email: String?) async throws -> User {
        if shouldFail {
            throw error
        }
        guard let existingUser = users.first(where: { $0.id == id }) else {
            throw APIError.notFound
        }
        return User(
            id: existingUser.id,
            name: name ?? existingUser.name,
            email: email ?? existingUser.email,
            avatar: existingUser.avatar,
            createdAt: existingUser.createdAt
        )
    }
    
    func deleteUser(id: UUID) async throws -> Void {
        if shouldFail {
            throw error
        }
        guard users.contains(where: { $0.id == id }) else {
            throw APIError.notFound
        }
    }
}
