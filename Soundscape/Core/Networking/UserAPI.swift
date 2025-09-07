//
//  UserAPI.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

enum UserAPI: APIRequest {
    case getUsers
    case getUser(id: UUID)
    case createUser(name: String, email: String)
    case updateUser(id: UUID, name: String?, email: String?)
    case deleteUser(id: UUID)
    
    var path: String {
        switch self {
        case .getUsers:
            return "/users"
        case .getUser(let id):
            return "/users/\(id.uuidString)"
        case .createUser:
            return "/users"
        case .updateUser(let id, _, _):
            return "/users/\(id.uuidString)"
        case .deleteUser(let id):
            return "/users/\(id.uuidString)"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getUsers, .getUser:
            return .GET
        case .createUser:
            return .POST
        case .updateUser:
            return .PUT
        case .deleteUser:
            return .DELETE
        }
    }
    
    var headers: [String: String] {
        let headers = ["Content-Type": "application/json"]
        
        switch self {
        case .createUser, .updateUser:
            break
        default:
            break
        }
        
        return headers
    }
    
    var body: Data? {
        switch self {
        case .createUser(let name, let email):
            let userData = CreateUserRequest(name: name, email: email)
            return try? JSONEncoder().encode(userData)
        case .updateUser(_, let name, let email):
            let userData = UpdateUserRequest(name: name, email: email)
            return try? JSONEncoder().encode(userData)
        default:
            return nil
        }
    }
}

// MARK: - Request Models
struct CreateUserRequest: Codable {
    let name: String
    let email: String
}

struct UpdateUserRequest: Codable {
    let name: String?
    let email: String?
}
