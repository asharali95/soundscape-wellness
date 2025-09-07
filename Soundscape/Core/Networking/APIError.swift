//
//  APIError.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case decodingFailed
    case serverError(Int)
    case networkError(Error)
    case unknown(Error)
    case noData
    case unauthorized
    case forbidden
    case notFound
    case timeout

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .decodingFailed:
            return "Failed to decode response"
        case .serverError(let code):
            return "Server error: \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .timeout:
            return "Request timeout"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .invalidURL:
            return "Please check the URL configuration"
        case .decodingFailed:
            return "The data format has changed. Please update the app."
        case .serverError:
            return "Please try again later"
        case .networkError:
            return "Please check your internet connection"
        case .unauthorized:
            return "Please log in again"
        case .forbidden:
            return "You don't have permission to access this resource"
        case .notFound:
            return "The requested resource was not found"
        case .timeout:
            return "The request took too long. Please try again."
        default:
            return "Please try again"
        }
    }
}
