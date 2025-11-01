//
//  CharactersVM.swift
//  RickandMorty
//
//  Created by Jr . on 10/23/25.
//

import Foundation
import SwiftUI
import Combine

enum LoadState: Equatable { case idle, loading, loaded, empty, failed(String) }

@MainActor
final class CharactersVM: ObservableObject {
    @Published var characters: [RMCharacter] = []
    @Published var info: Info? = nil
    @Published var state: LoadState = .idle
    @Published var searchText: String = ""

    private let api = APIClient()
    private(set) var currentPage: Int = 1

    func firstLoad() async { await load(page: 1, name: nil) }

    func applySearch() async {
        currentPage = 1
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }

    func nextPage() async {
        guard info?.next != nil else { return }
        currentPage += 1
        await reload()
    }

    func prevPage() async {
        guard info?.prev != nil else { return }
        if currentPage > 1 { currentPage -= 1 }
        await reload()
    }

    func reload() async {
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }

    private func load(page: Int, name: String?) async {
        state = .loading
        do {
            let resp = try await api.fetchCharacters(page: page, name: name)
            characters = resp.results
            info = resp.info
            state = .loaded
        } catch {
            characters = []
            state = .failed(error.localizedDescription)
        }
    }
}

