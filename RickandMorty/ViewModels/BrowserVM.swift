//
//  BrowserVM.swift
//  RickandMorty
//
//  Created by Jr . on 10/30/25.
//

import Foundation
import SwiftUI
import Combine

enum Resource: String, CaseIterable, Identifiable {
    case characters = "Characters"
    case episodes   = "Episodes"
    case locations  = "Locations"
    var id: String { rawValue }
}

@MainActor
final class BrowserVM: ObservableObject {
    @Published var selected: Resource = .characters {
        didSet { currentPage = 1; startLoad(reset: true) }
    }
    @Published var searchText: String = "" {
        didSet { startDebouncedSearch() } 
    }

    @Published var state: LoadState = .idle
    @Published var info: Info? = nil

    // Results per type
    @Published var characters: [RMCharacter] = []
    @Published var episodes: [RMEpisode] = []
    @Published var locations: [RMLocation] = []

    private let api = APIClient()
    private(set) var currentPage: Int = 1

    // Cancellation
    private var currentTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?

    // MARK: Public API

    func firstLoad() { startLoad(reset: true) }
    func nextPage() { guard info?.next != nil else { return }; currentPage += 1; startLoad(reset: false) }
    func prevPage() { guard info?.prev != nil else { return }; if currentPage > 1 { currentPage -= 1 }; startLoad(reset: false) }
    func clearSearch() { searchText = "" }

    // MARK: Debounced search (≈300ms)
    private func startDebouncedSearch() {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            await self?.resetToFirstPageAndLoad()
        }
    }
    private func resetToFirstPageAndLoad() {
        currentPage = 1
        startLoad(reset: true)
    }

    // MARK: Core loader with cancellation
    private func startLoad(reset: Bool) {
        currentTask?.cancel()
        currentTask = Task { [weak self] in
            await self?.load(reset: reset)
        }
    }

    private func load(reset: Bool) async {
        guard !Task.isCancelled else { return }
        state = .loading
        do {
            switch selected {
            case .characters:
                let resp = try await api.fetchCharacters(page: currentPage, name: searchText.nilIfBlank)
                guard !Task.isCancelled else { return }
                if reset { characters.removeAll() }
                characters = resp.results
                info = resp.info

            case .episodes:
                let resp = try await api.fetchEpisodes(page: currentPage, name: searchText.nilIfBlank)
                guard !Task.isCancelled else { return }
                if reset { episodes.removeAll() }
                episodes = resp.results
                info = resp.info

            case .locations:
                let resp = try await api.fetchLocations(page: currentPage, name: searchText.nilIfBlank)
                guard !Task.isCancelled else { return }
                if reset { locations.removeAll() }
                locations = resp.results
                info = resp.info
            }

            // Empty-state vs loaded
            let isEmpty: Bool = {
                switch selected {
                case .characters: return characters.isEmpty
                case .episodes:   return episodes.isEmpty
                case .locations:  return locations.isEmpty
                }
            }()
            state = isEmpty ? .empty : .loaded
        } catch {
            // If this task was cancelled, do nothing
            if Task.isCancelled { return }
            state = .failed(error.localizedDescription)
            info = nil
        }
    }
}

private extension String {
    var nilIfBlank: String? { self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : self }
}
