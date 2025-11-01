//
//  BrowserView.swift
//  RickandMorty
//
//  Created by Jr . on 10/30/25.
//

import SwiftUI


struct BrowserView: View {
    @StateObject private var vm = BrowserVM()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // selector
                Picker("Resource", selection: $vm.selected) {
                    ForEach(Resource.allCases) { res in
                        Text(res.rawValue).tag(res)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                content
                    .overlay(alignment: .bottom) { bottomPager }
            }
            .navigationTitle("Rick & Morty")
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer, prompt: "Search by name")
            .toolbar {
                if case .failed = vm.state {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { vm.firstLoad() } label: { Label("Retry", systemImage: "arrow.clockwise") }
                    }
                }
                if !$vm.searchText.wrappedValue.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Clear") { vm.clearSearch() }
                    }
                }
            }
            .task { if case .idle = vm.state { vm.firstLoad() } }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch vm.state {
        case .idle, .loading where currentDataIsEmpty:
            VStack(spacing: 8) {
                ProgressView()
                Text("Loading…").foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .failed(let message) where currentDataIsEmpty:
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle").font(.largeTitle)
                Text(message).multilineTextAlignment(.center)
                Button("Retry") { vm.firstLoad() }.buttonStyle(.borderedProminent)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .empty:
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.largeTitle)
                Text("No results found").foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        default:
            List {
                switch vm.selected {
                case .characters:
                    ForEach(vm.characters) { c in
                        NavigationLink(value: c) { CharacterRow(character: c) }
                    }

                case .episodes:
                    ForEach(vm.episodes) { e in
                        EpisodeRow(episode: e)
                    }

                case .locations:
                    ForEach(vm.locations) { l in
                        LocationRow(location: l)
                    }
                }
            }
            .listStyle(.plain)
            .navigationDestination(for: RMCharacter.self) { c in
                CharacterDetailView(character: c)
            }
            .refreshable { vm.firstLoad() } // pull to refresh
        }
    }

    private var currentDataIsEmpty: Bool {
        switch vm.selected {
        case .characters: return vm.characters.isEmpty
        case .episodes:   return vm.episodes.isEmpty
        case .locations:  return vm.locations.isEmpty
        }
    }

    private var bottomPager: some View {
        HStack(spacing: 12) {
            Button { vm.prevPage() } label: { Label("Prev", systemImage: "chevron.left") }
                .disabled(!(vm.info?.prev != nil))

            Spacer()

            if let pages = vm.info?.pages, pages > 0 {
                Text("Page \(vm.currentPage) of \(pages)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button { vm.nextPage() } label: { Label("Next", systemImage: "chevron.right") }
                .disabled(!(vm.info?.next != nil))
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.thinMaterial)
    }
}


private extension Text {
    init(vmValue keyPath: KeyPath<BrowserVM, Int>) {
        self.init("\(0)") 
    }
}
