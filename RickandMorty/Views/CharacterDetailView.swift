//
//  CharacterDetailView.swift
//  RickandMorty
//
//  Created by Jr . on 10/28/25.
//

import SwiftUI

struct CharacterDetailView: View {
    let character: RMCharacter
    @State private var note: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: character.image)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView().frame(maxWidth: .infinity, minHeight: 250)
                    case .success(let img):
                        img.resizable().scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    case .failure:
                        Image(systemName: "photo")
                            .resizable().scaledToFit().frame(height: 250)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity)

                GroupBox("Info") {
                    VStack(alignment: .leading, spacing: 8) {
                        LabeledContent("Name", value: character.name)
                        LabeledContent("Species", value: character.species)
                        LabeledContent("Status", value: character.status)
                        LabeledContent("Episodes", value: "\(character.episode.count)")
                    }
                }

                GroupBox("Notes") {
                    TextEditor(text: $note)
                        .frame(minHeight: 140)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.quaternary))
                        .onChange(of: note) { newValue in
                            CharcatersNotes.save(newValue, for: character.id)
                        }
                }
            }
            .padding()
        }
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { note = CharcatersNotes.load(for: character.id) }
    }
}
