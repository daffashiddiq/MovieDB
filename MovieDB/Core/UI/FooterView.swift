//
//  FooterView.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI

struct FooterView: View {
    let state: FooterState
    var endText = "You've reached the end"
    let onRetry: () -> Void

    var body: some View {
        Group {
            switch state {
            case .hidden:
                Color.clear.frame(height: 1)

            case .loading:
                ProgressView()

            case .end:
                Text(endText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

            case .error(let message):
                VStack(spacing: 8) {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry", action: onRetry)
                        .buttonStyle(.bordered)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}
