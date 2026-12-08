//
//  ReviewRowDisplayModel.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

struct ReviewRowDisplayModel: Identifiable, Equatable, Sendable {
    let id: String
    let author: String
    let initials: String
    let avatarURL: URL?
    let rating: String?
    let date: String?
    let content: AttributedString
    let isLong: Bool
    let originalURL: URL?
}

extension ReviewRowDisplayModel {
    init(_ review: Review) {
        let details = review.authorDetails
        let name = [details?.name, details?.username]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .first { !$0.isEmpty } ?? review.author

        id = review.id
        author = name
        initials = Self.initials(from: name)
        avatarURL = TMDBImage.url(details?.avatarPath, size: .w185)
        rating = details?.rating.map { "\(Int($0.rounded()))/10" }
        date = Self.formattedDate(review.createdAt)
        content = Self.cleanContent(review.content)
        isLong = Self.isLong(String(content.characters))
        originalURL = review.url.flatMap(URL.init(string:))
    }

    static func initials(from name: String) -> String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    static func formattedDate(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let withFraction = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        let withoutFraction = Date.ISO8601FormatStyle()
        guard let date = (try? withFraction.parse(raw)) ?? (try? withoutFraction.parse(raw)) else {
            return nil
        }
        return date.formatted(date: .abbreviated, time: .omitted)
    }

    static func cleanContent(_ raw: String) -> AttributedString {
        let text = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }
    
    static func isLong(_ text: String) -> Bool {
        text.count > 250 || text.split(separator: "\n").count > ReviewCard.collapsedLineLimit
    }
}
