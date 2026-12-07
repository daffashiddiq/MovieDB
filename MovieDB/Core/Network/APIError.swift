//
//  APIError.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

enum APIError: Error, Equatable {
    case noInternet, timeout, cancelled
    case unauthorized, notFound, rateLimited
    case server(statusCode: Int)
    case decoding, invalidURL, unknown

    static func from(_ error: Error) -> APIError {
        if let apiError = error as? APIError { return apiError }
        if error is CancellationError { return .cancelled }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed: return .noInternet
            case .timedOut:  return .timeout
            case .cancelled: return .cancelled
            default:         return .unknown
            }
        }
        if error is DecodingError { return .decoding }
        return .unknown
    }

    var userMessage: String {
        switch self {
        case .noInternet:   "No internet connection. Check your network and try again."
        case .timeout:      "The request took too long. Please try again."
        case .unauthorized: "Couldn't authenticate with the movie service."
        case .notFound:     "We couldn't find what you're looking for."
        case .rateLimited:  "Too many requests. Please wait a moment."
        case .server:       "The server is having trouble. Please try again later."
        case .decoding:     "We received unexpected data."
        case .cancelled, .invalidURL, .unknown: "Something went wrong. Please try again."
        }
    }
}
