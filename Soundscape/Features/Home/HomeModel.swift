//
//  HomeModel.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

struct HomeModel {
    let users: [User]
    let isLoading: Bool
    let errorMessage: String?
    let lastUpdated: Date?
    
    init(
        users: [User] = [],
        isLoading: Bool = false,
        errorMessage: String? = nil,
        lastUpdated: Date? = nil
    ) {
        self.users = users
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.lastUpdated = lastUpdated
    }
    
    var hasError: Bool {
        errorMessage != nil
    }
    
    var isEmpty: Bool {
        users.isEmpty && !isLoading
    }
    
    var userCount: Int {
        users.count
    }
}
