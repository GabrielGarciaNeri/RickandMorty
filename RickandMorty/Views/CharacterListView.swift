//
//  CharacterListView.swift
//  RickandMorty
//
//  Created by Jr . on 10/28/25.
//

import SwiftUI


struct CharacterListView: View {
    @StateObject private var vm = CharactersVM()

    var body: some View {
        NavigationStack {
            Group {
                switch vm.state {
                case .idle, .loading where vm.characters.isEmpty:
                    VStack { ProgressView(); Text("Loading...").foregroundStyle(.secondary) }

                case .failed(let message) where vm.characters.isEmpty:
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle").font(.largeTitle)
                        Text(message).multilineTextAlignment(.center)
                        Button("Retry") { Task { await vm.reload() } }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding()

                default:
                    List(vm.characters) { (character: RMCharacter) in
                        NavigationLink(value: character) {
                            CharacterRow(character: character)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable { await vm.reload() }
                }
            }
            .navigationTitle("Characters")
            .navigationDestination(for: RMCharacter.self) { character in
                CharacterDetailView(character: character)
            }
            .toolbar { toolbarContent }
            .searchable(text: $vm.searchText,
                        placement: .navigationBarDrawer,
                        prompt: "Search by name")
            .onSubmit(of: .search) { Task { await vm.applySearch() } }
            .task { if case .idle = vm.state { await vm.firstLoad() } }
            .overlay(alignment: .bottom) { bottomPager }
        }
    }

    private var bottomPager: some View {
        HStack(spacing: 12) {
            Button {
                Task { await vm.prevPage() }
            } label: {
                Label("Prev", systemImage: "chevron.left")
            }
            .disabled(!(vm.info?.prev != nil))

            Spacer()

            if let totalPages = vm.info?.pages, totalPages > 0 {
                Text("Page \(vm.currentPage) of \(totalPages)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                Task { await vm.nextPage() }
            } label: {
                Label("Next", systemImage: "chevron.right")
            }
            .disabled(!(vm.info?.next != nil))
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.thinMaterial)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if case .failed = vm.state {
                Button { Task { await vm.reload() } } label: {
                    Label("Retry", systemImage: "arrow.clockwise")
                }
            }
        }
        ToolbarItem(placement: .topBarLeading) {
            if !vm.searchText.isEmpty {
                Button("Clear") {
                    vm.searchText = ""
                    Task { await vm.applySearch() }
                }
            }
        }
    }
}
