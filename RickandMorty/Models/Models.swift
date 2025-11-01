//
//  Models.swift
//  RickandMorty
//
//  Created by Jr . on 10/23/25.
//

import Foundation

// Generic paged envelope used by all endpoints
struct PagedResponse<T: Codable>: Codable {
    let info: Info
    let results: [T]
}

struct Info: Codable, Hashable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

struct RMCharacter: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
    let episode: [String]
}

struct RMEpisode: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let air_date: String
    let episode: String   // Formatted as S01E01, straight from the API
}

struct RMLocation: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
}

