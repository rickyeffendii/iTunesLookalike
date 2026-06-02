//
//  iTunes_LookalikeUITests.swift
//  iTunes LookalikeUITests
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation

struct Song: Identifiable, Codable, Equatable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let collectionName: String?
    let artworkUrl100: String?
    let previewUrl: String?

    var id: Int { trackId }
    var artworkURL: URL? { artworkUrl100.flatMap(URL.init) }
    var previewURL: URL? { previewUrl.flatMap(URL.init) }
    var albumName: String { collectionName ?? "Unknown Album" }

    static func == (lhs: Song, rhs: Song) -> Bool {
        lhs.trackId == rhs.trackId
    }
}

struct iTunesResponse: Codable {
    let resultCount: Int
    let results: [Song]
}
