//
//  ReviewCard.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Kingfisher
import SwiftUI

struct ReviewCard: View {
    nonisolated static let collapsedLineLimit = 6

    let review: ReviewRowDisplayModel
    var isExpanded = false
    var onToggleExpand: (() -> Void)?
    var onReadOriginal: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                AvatarView(url: review.avatarURL, initials: review.initials)

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author)
                        .font(.subheadline.weight(.semibold))
                    if let date = review.date {
                        Text(date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if let rating = review.rating {
                    Label(rating, systemImage: "star.fill")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.yellow.opacity(0.2), in: Capsule())
                }
            }

            Text(review.content)
                .font(.callout)
                .lineLimit(isExpanded ? nil : Self.collapsedLineLimit)

            HStack {
                if review.isLong, let onToggleExpand {
                    Button(isExpanded ? "Show less" : "Show more", action: onToggleExpand)
                }
                Spacer()
                if let onReadOriginal {
                    Button("Read on TMDB", action: onReadOriginal)
                        .foregroundStyle(.secondary)
                }
            }
            .font(.caption.weight(.semibold))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct AvatarView: View {
    let url: URL?
    let initials: String

    var body: some View {
        Group {
            if let url {
                KFImage(url)
                    .placeholder { initialsView }
                    .resizable()
                    .scaledToFill()
            } else {
                initialsView
            }
        }
        .frame(width: 36, height: 36)
        .clipShape(Circle())
    }

    private var initialsView: some View {
        Circle()
            .fill(.quaternary)
            .overlay {
                Text(initials)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
    }
}
