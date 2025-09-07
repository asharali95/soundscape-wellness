//
//  ProfileViewModel.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published private(set) var model = ProfileModel()
    
    private let repository: UserRepository
    private let userId: UUID
    private var cancellables = Set<AnyCancellable>()
    
    init(repository: UserRepository, userId: UUID) {
        self.repository = repository
        self.userId = userId
    }
    
    // MARK: - Computed Properties
    var user: User? {
        model.user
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
    
    var hasUser: Bool {
        model.hasUser
    }
    
    var isEditing: Bool {
        model.isEditing
    }
    
    var editedName: String {
        model.editedName
    }
    
    var editedEmail: String {
        model.editedEmail
    }
    
    var canSave: Bool {
        model.canSave
    }
    
    // MARK: - Actions
    func loadUser() async {
        updateModel { $0.copy(isLoading: true, errorMessage: nil) }
        
        do {
            let user = try await repository.getUser(by: userId)
            updateModel { 
                $0.copy(
                    user: user, 
                    isLoading: false,
                    editedName: user.name,
                    editedEmail: user.email
                ) 
            }
        } catch {
            updateModel { $0.copy(isLoading: false, errorMessage: error.localizedDescription) }
        }
    }
    
    func startEditing() {
        guard let user = user else { return }
        updateModel { $0.copy(isEditing: true, editedName: user.name, editedEmail: user.email) }
    }
    
    func cancelEditing() {
        updateModel { $0.copy(errorMessage: nil, isEditing: false) }
    }
    
    func updateEditedName(_ name: String) {
        updateModel { $0.copy(editedName: name) }
    }
    
    func updateEditedEmail(_ email: String) {
        updateModel { $0.copy(editedEmail: email) }
    }
    
    func saveChanges() async {
        guard canSave else { return }
        
        updateModel { $0.copy(isLoading: true, errorMessage: nil) }
        
        do {
            let updatedUser = try await repository.updateUser(
                id: userId,
                name: editedName.trimmed,
                email: editedEmail.trimmed
            )
            updateModel { 
                $0.copy(
                    user: updatedUser, 
                    isLoading: false, 
                    isEditing: false,
                    editedName: updatedUser.name,
                    editedEmail: updatedUser.email
                ) 
            }
        } catch {
            updateModel { $0.copy(isLoading: false, errorMessage: error.localizedDescription) }
        }
    }
    
    func clearError() {
        updateModel { $0.copy(errorMessage: nil) }
    }
    
    // MARK: - Private Methods
    private func updateModel(_ update: (ProfileModel) -> ProfileModel) {
        model = update(model)
    }
}

// MARK: - ProfileModel Extensions
private extension ProfileModel {
    func copy(
        user: User? = nil,
        isLoading: Bool? = nil,
        errorMessage: String? = nil,
        isEditing: Bool? = nil,
        editedName: String? = nil,
        editedEmail: String? = nil
    ) -> ProfileModel {
        ProfileModel(
            user: user ?? self.user,
            isLoading: isLoading ?? self.isLoading,
            errorMessage: errorMessage ?? self.errorMessage,
            isEditing: isEditing ?? self.isEditing,
            editedName: editedName ?? self.editedName,
            editedEmail: editedEmail ?? self.editedEmail
        )
    }
}
