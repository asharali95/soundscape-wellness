//
//  APIHandler.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import Foundation
import Combine

protocol APIHandling {
    func request<T: Decodable>(_ request: APIRequest, as type: T.Type) async throws -> T
    func request(_ request: APIRequest) async throws -> Data
}

final class APIHandler: APIHandling {
    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(baseURL: String, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        
        // Configure decoder
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    func request<T: Decodable>(_ request: APIRequest, as type: T.Type) async throws -> T {
        let data = try await self.request(request)
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingFailed
        }
    }
    
    func request(_ request: APIRequest) async throws -> Data {
        let urlRequest = try request.buildURLRequest(baseURL: baseURL)
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown(NSError(domain: "InvalidResponse", code: 0))
            }
            
            try validateResponse(httpResponse)
            
            return data
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    private func validateResponse(_ response: HTTPURLResponse) throws {
        switch response.statusCode {
        case 200...299:
            return
        case 401:
            throw APIError.unauthorized
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        case 408:
            throw APIError.timeout
        case 500...599:
            throw APIError.serverError(response.statusCode)
        default:
            throw APIError.serverError(response.statusCode)
        }
    }
}

// MARK: - Mock API Handler for Testing
final class MockAPIHandler: APIHandling {
    private let mockData: [String: Data]
    private let shouldFail: Bool
    private let error: APIError
    
    init(mockData: [String: Data] = [:], shouldFail: Bool = false, error: APIError = .unknown(NSError())) {
        self.mockData = mockData
        self.shouldFail = shouldFail
        self.error = error
    }
    
    func request<T: Decodable>(_ request: APIRequest, as type: T.Type) async throws -> T {
        if shouldFail {
            throw error
        }
        
        let data = try await self.request(request)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func request(_ request: APIRequest) async throws -> Data {
        if shouldFail {
            throw error
        }
        
        guard let data = mockData[request.path] else {
            throw APIError.noData
        }
        
        return data
    }
}
