//
//  LocationRow.swift
//  RickandMorty
//
//  Created by Jr . on 10/30/25.
//

import SwiftUI

struct LocationRow: View {
    let location: RMLocation
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(location.name).font(.headline)
                Text("\(location.type) · \(location.dimension)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Residents: \(location.residents.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}
