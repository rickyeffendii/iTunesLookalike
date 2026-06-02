//
//  iTunes_LookalikeTests.swift
//  iTunes LookalikeTests
//
//  Created by Ricky Effendi on 30/05/26.
//

import XCTest
@testable import iTunes_Lookalike

@MainActor
final class AppSanityTests: XCTestCase {

    func test_songModel_identityByTrackId() {
        let a: Song = Song(trackId: 42, trackName: "A", artistName: "Artist",
                           collectionName: nil, artworkUrl100: nil, previewUrl: nil)
        let b: Song = Song(trackId: 42, trackName: "B", artistName: "Other",
                           collectionName: nil, artworkUrl100: nil, previewUrl: nil)
        XCTAssertEqual(a, b, "Songs with the same trackId should be equal")
    }

    func test_songModel_albumNameFallback() {
        let song: Song = Song(trackId: 1, trackName: "T", artistName: "A",
                              collectionName: nil, artworkUrl100: nil, previewUrl: nil)
        XCTAssertEqual(song.albumName, "Unknown Album")
    }

    func test_networkError_descriptions_areNonEmpty() {
        let errors: [NetworkError] = [.invalidURL, .noResults, .noInternet,
                                      .networkFailure("fail"), .decodingFailure]
        for error in errors {
            XCTAssertFalse(error.localizedDescription.isEmpty,
                           "\(error) should have a non-empty description")
        }
    }
}
