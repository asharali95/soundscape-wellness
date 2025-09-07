//
//  UserRepository.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation
import Combine

protocol UserRepository {
    func getUsers() async throws -> [User]
    func getUser(by id: UUID) async throws -> User
    func createUser(name: String, email: String) async throws -> User
    func updateUser(id: UUID, name: String?, email: String?) async throws -> User
    func deleteUser(id: UUID) async throws -> Void
    
    // Cached data access
    func getCachedUsers() -> [User]
    func cacheUsers(_ users: [User])
}

final class UserRepositoryImpl: UserRepository {
    private let service: UserService
    private var cachedUsers: [User] = []
    
    init(service: UserService) {
        self.service = service
    }
    
    func getUsers() async throws -> [User] {
        let users = try await service.fetchUsers()
        cacheUsers(users)
        return users
    }
    
    func getUser(by id: UUID) async throws -> User {
        // Try cache first
        if let cachedUser = cachedUsers.first(where: { $0.id == id }) {
            return cachedUser
        }
        
        // Fetch from service
        let user = try await service.fetchUser(by: id)
        
        // Update cache
        if let index = cachedUsers.firstIndex(where: { $0.id == id }) {
            cachedUsers[index] = user
        } else {
            cachedUsers.append(user)
        }
        
        return user
    }
    
    func createUser(name: String, email: String) async throws -> User {
        let user = try await service.createUser(name: name, email: email)
        cachedUsers.append(user)
        return user
    }
    
    func updateUser(id: UUID, name: String?, email: String?) async throws -> User {
        let user = try await service.updateUser(id: id, name: name, email: email)
        
        // Update cache
        if let index = cachedUsers.firstIndex(where: { $0.id == id }) {
            cachedUsers[index] = user
        }
        
        return user
    }
    
    func deleteUser(id: UUID) async throws -> Void {
        try await service.deleteUser(id: id)
        
        // Remove from cache
        cachedUsers.removeAll { $0.id == id }
    }
    
    func getCachedUsers() -> [User] {
        return cachedUsers
    }
    
    func cacheUsers(_ users: [User]) {
        self.cachedUsers = users
    }
}

// MARK: - Mock User Repository for Testing
final class MockUserRepository: UserRepository {
    private let users: [User]
    private let shouldFail: Bool
    private let error: APIError
    
    init(users: [User] = User.sampleUsers, shouldFail: Bool = false, error: APIError = .unknown(NSError())) {
        self.users = users
        self.shouldFail = shouldFail
        self.error = error
    }
    
    func getUsers() async throws -> [User] {
        if shouldFail {
            throw error
        }
        return users
    }
    
    func getUser(by id: UUID) async throws -> User {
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
    
    func getCachedUsers() -> [User] {
        return users
    }
    
    func cacheUsers(_ users: [User]) {
        // Mock implementation - no actual caching
    }
}
