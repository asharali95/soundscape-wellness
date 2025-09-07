//
//  DependencyContainer.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation
import SwiftUI

// MARK: - Dependency Container
final class DependencyContainer {
    static let shared = DependencyContainer()
    
    private init() {}
    
    // MARK: - API Layer
    lazy var apiHandler: APIHandling = {
        #if DEBUG
        // Use mock data in debug mode
        return MockAPIHandler(
            mockData: [
                "/users": try! JSONEncoder().encode(User.sampleUsers)
            ]
        )
        #else
        // Use real API in release mode
        return APIHandler(baseURL: "https://api.example.com")
        #endif
    }()
    
    // MARK: - Services
    @MainActor
    lazy var userService: UserService = {
        UserServiceImpl(api: apiHandler)
    }()
    
    // MARK: - Repositories
    @MainActor
    lazy var userRepository: UserRepository = {
        UserRepositoryImpl(service: userService)
    }()
    
    // MARK: - ViewModels
    @MainActor
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(repository: userRepository)
    }
    
    @MainActor
    func makeProfileViewModel(userId: UUID) -> ProfileViewModel {
        ProfileViewModel(repository: userRepository, userId: userId)
    }
}

// MARK: - Environment Key
struct DependencyContainerKey: EnvironmentKey {
    static let defaultValue = DependencyContainer.shared
}

extension EnvironmentValues {
    var dependencies: DependencyContainer {
        get { self[DependencyContainerKey.self] }
        set { self[DependencyContainerKey.self] = newValue }
    }
}
