//
//  CharacterRow.swift
//  RickandMorty
//
//  Created by Jr . on 10/28/25.
//

import SwiftUI

struct CharacterRow: View {
    let character: RMCharacter

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: character.image)) { phase in
                switch phase {
                case .empty:
                    ProgressView().frame(width: 60, height: 60)
                case .success(let img):
                    img.resizable().scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                case .failure:
                    Image(systemName: "photo").frame(width: 60, height: 60)
                @unknown default:
                    EmptyView().frame(width: 60, height: 60)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(character.name).font(.headline)
                Text("\(character.species) • \(character.status)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}
