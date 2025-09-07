//
//  APIRequest.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation

protocol APIRequest {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
    var queryParameters: [String: String] { get }
}

extension APIRequest {
    var headers: [String: String] { [:] }
    var body: Data? { nil }
    var queryParameters: [String: String] { [:] }
}

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
    case PATCH = "PATCH"
}

// MARK: - Request Builder
extension APIRequest {
    func buildURLRequest(baseURL: String) throws -> URLRequest {
        guard var urlComponents = URLComponents(string: baseURL + path) else {
            throw APIError.invalidURL
        }
        
        // Add query parameters
        if !queryParameters.isEmpty {
            urlComponents.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // Add headers
        headers.forEach { key, value in
            request.addValue(value, forHTTPHeaderField: key)
        }
        
        // Add body
        request.httpBody = body
        
        return request
    }
}
