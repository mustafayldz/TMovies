//
//  ApiClient.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        var components = URLComponents(string: Constants.baseURL + endpoint.path)
        components?.queryItems = endpoint.queryItems

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        print("Request URL:", url.absoluteString)

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        print("Status code:", httpResponse.statusCode)
        print("Response size:", data.count)

        guard 200..<300 ~= httpResponse.statusCode else {
            let raw = String(data: data, encoding: .utf8) ?? "nil"
            print("Server error body:", raw)
            throw NetworkError.serverError(httpResponse.statusCode)
        }

        guard !data.isEmpty else {
            print("Response data is empty.")
            throw NetworkError.decodingFailed
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Decoding error:", error)
            print("Raw response:", String(data: data, encoding: .utf8) ?? "nil")
            throw NetworkError.decodingFailed
        }
    }
}
