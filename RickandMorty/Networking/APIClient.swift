//
//  APIClient.swift
//  RickandMorty
//
//  Created by Jr . on 10/23/25.
//


import Foundation

struct APIClient {
    private let baseURL = URL(string: "https://rickandmortyapi.com/api")!

    private func get(_ path: String, query: [URLQueryItem]? = nil) async throws -> Data {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: true)!
        comps.queryItems = query
        let url = comps.url!
        let (data, resp) = try await URLSession.shared.data(from: url)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    func fetchCharacters(page: Int?, name: String?) async throws -> PagedResponse<RMCharacter> {
        var items: [URLQueryItem] = []
        if let page { items.append(URLQueryItem(name: "page", value: String(page))) }
        if let name, !name.isEmpty { items.append(URLQueryItem(name: "name", value: name)) }
        let data = try await get("character", query: items.isEmpty ? nil : items)
        return try JSONDecoder().decode(PagedResponse<RMCharacter>.self, from: data)
    }

    func fetchEpisodes(page: Int?, name: String?) async throws -> PagedResponse<RMEpisode> {
        var items: [URLQueryItem] = []
        if let page { items.append(URLQueryItem(name: "page", value: String(page))) }
        if let name, !name.isEmpty { items.append(URLQueryItem(name: "name", value: name)) }
        let data = try await get("episode", query: items.isEmpty ? nil : items)
        return try JSONDecoder().decode(PagedResponse<RMEpisode>.self, from: data)
    }

    func fetchLocations(page: Int?, name: String?) async throws -> PagedResponse<RMLocation> {
        var items: [URLQueryItem] = []
        if let page { items.append(URLQueryItem(name: "page", value: String(page))) }
        if let name, !name.isEmpty { items.append(URLQueryItem(name: "name", value: name)) }
        let data = try await get("location", query: items.isEmpty ? nil : items)
        return try JSONDecoder().decode(PagedResponse<RMLocation>.self, from: data)
    }
}
