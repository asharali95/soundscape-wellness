//
//  ProfileModel.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

struct ProfileModel {
    let user: User?
    let isLoading: Bool
    let errorMessage: String?
    let isEditing: Bool
    let editedName: String
    let editedEmail: String
    
    init(
        user: User? = nil,
        isLoading: Bool = false,
        errorMessage: String? = nil,
        isEditing: Bool = false,
        editedName: String = "",
        editedEmail: String = ""
    ) {
        self.user = user
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.isEditing = isEditing
        self.editedName = editedName
        self.editedEmail = editedEmail
    }
    
    var hasError: Bool {
        errorMessage != nil
    }
    
    var hasUser: Bool {
        user != nil
    }
    
    var canSave: Bool {
        guard let user = user else { return false }
        return !editedName.trimmed.isEmpty && 
               editedEmail.isValidEmail && 
               (editedName != user.name || editedEmail != user.email)
    }
}
