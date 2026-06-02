//
//  NetworkError.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case noResults
    case noInternet
    case networkFailure(String)
    case decodingFailure

    var errorDescription: String? {
        switch self {
        case .invalidURL:          
            return "Invalid URL."
        case .noResults:           
            return "No songs found for this artist."
        case .noInternet:          
            return "No internet connection. Check your network and try again."
        case .networkFailure(let msg):
            return msg
        case .decodingFailure:     
            return "Failed to parse server response."
        }
    }
}
