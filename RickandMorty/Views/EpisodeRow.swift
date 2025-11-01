//
//  EpisodeRow.swift
//  RickandMorty
//
//  Created by Jr . on 10/30/25.
//

import SwiftUI

struct EpisodeRow: View {
    let episode: RMEpisode
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(episode.episode).font(.headline)    
                Text(episode.name).font(.subheadline)
                Text(episode.air_date).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}
