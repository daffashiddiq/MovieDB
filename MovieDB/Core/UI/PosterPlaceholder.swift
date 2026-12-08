//
//  PosterPlaceholder.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI

struct PosterPlaceholder: View {
    var body: some View {
        Rectangle()
            .fill(.quaternary)
            .overlay {
                Image(systemName: "film")
                    .font(.title)
                    .foregroundStyle(.secondary)
            }
    }
}
