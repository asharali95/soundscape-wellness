//
//  HomeViewModel.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var model = HomeModel()
    
    private let repository: UserRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(repository: UserRepository) {
        self.repository = repository
    }
    
    // MARK: - Computed Properties
    var users: [User] {
        model.users
    }
    
    var isLoading: Bool {
        model.isLoading
    }
    
    var errorMessage: String? {
        model.errorMessage
    }
    
    var hasError: Bool {
        model.hasError
    }
    
    var isEmpty: Bool {
        model.isEmpty
    }
    
    var userCount: Int {
        model.userCount
    }
    
    // MARK: - Actions
    func loadUsers() async {
        updateModel { $0.copy(isLoading: true, errorMessage: nil) }
        
        do {
            let users = try await repository.getUsers()
            updateModel { $0.copy(users: users, isLoading: false, lastUpdated: Date()) }
        } catch {
            updateModel { $0.copy(isLoading: false, errorMessage: error.localizedDescription) }
        }
    }
    
    func refreshUsers() async {
        await loadUsers()
    }
    
    func clearError() {
        updateModel { $0.copy(errorMessage: nil) }
    }
    
    func createUser(name: String, email: String) async {
        guard !name.trimmed.isEmpty && email.isValidEmail else {
            updateModel { $0.copy(errorMessage: "Please provide valid name and email") }
            return
        }
        
        updateModel { $0.copy(isLoading: true, errorMessage: nil) }
        
        do {
            let newUser = try await repository.createUser(name: name.trimmed, email: email.trimmed)
            updateModel { $0.copy(users: $0.users + [newUser], isLoading: false) }
        } catch {
            updateModel { $0.copy(isLoading: false, errorMessage: error.localizedDescription) }
        }
    }
    
    func deleteUser(at indexSet: IndexSet) async {
        guard let index = indexSet.first else { return }
        let user = users[index]
        
        updateModel { $0.copy(isLoading: true, errorMessage: nil) }
        
        do {
            try await repository.deleteUser(id: user.id)
            updateModel { $0.copy(users: $0.users.filter { $0.id != user.id }, isLoading: false) }
        } catch {
            updateModel { $0.copy(isLoading: false, errorMessage: error.localizedDescription) }
        }
    }
    
    // MARK: - Private Methods
    private func updateModel(_ update: (HomeModel) -> HomeModel) {
        model = update(model)
    }
}

// MARK: - HomeModel Extensions
private extension HomeModel {
    func copy(
        users: [User]? = nil,
        isLoading: Bool? = nil,
        errorMessage: String? = nil,
        lastUpdated: Date? = nil
    ) -> HomeModel {
        HomeModel(
            users: users ?? self.users,
            isLoading: isLoading ?? self.isLoading,
            errorMessage: errorMessage ?? self.errorMessage,
            lastUpdated: lastUpdated ?? self.lastUpdated
        )
    }
}
