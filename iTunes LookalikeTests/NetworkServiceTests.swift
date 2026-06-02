//
//  NetworkServiceTests.swift
//  iTunes LookalikeTests
//
//  Created by Ricky Effendi on 30/05/26.
//

import XCTest
import Foundation
@testable import iTunes_Lookalike

@MainActor
final class NetworkServiceTests: XCTestCase {

    // MARK: - Helpers

    private func makeService() -> NetworkService {
        let config: URLSessionConfiguration = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return NetworkService(configuration: config)
    }

    private static func okResponse() -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: "https://itunes.apple.com/search")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    private static func encodedSongs(count: Int) throws -> Data {
        let songs: [Song] = count == 0 ? [] : (1...count).map { i in
            Song(trackId: i, trackName: "Track \(i)", artistName: "Artist",
                 collectionName: "Album", artworkUrl100: nil, previewUrl: nil)
        }
        return try JSONEncoder().encode(iTunesResponse(resultCount: count, results: songs))
    }

    override func tearDown() {
        MockURLProtocol.requestHandler = nil
        super.tearDown()
    }

    // MARK: - Success

    func test_searchSongs_validResponse_returnsSongs() async throws {
        let sut: NetworkService = makeService()
        MockURLProtocol.requestHandler = { _ in
            (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 3))
        }

        let songs: [Song] = try await sut.searchSongs(for: "Beatles")

        XCTAssertEqual(songs.count, 3)
        XCTAssertEqual(songs.first?.trackName, "Track 1")
    }

    func test_searchSongs_emptyResults_throwsNoResults() async {
        let sut: NetworkService = makeService()
        MockURLProtocol.requestHandler = { _ in
            (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 0))
        }

        do {
            _ = try await sut.searchSongs(for: "xyznotfound")
            XCTFail("Expected NetworkError.noResults to be thrown")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .noResults)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func test_searchSongs_emptyArtist_returnsEmptyWithoutNetworkCall() async throws {
        var requestMade: Bool = false
        MockURLProtocol.requestHandler = { _ in
            requestMade = true
            return (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 1))
        }

        let songs: [Song] = try await makeService().searchSongs(for: "")

        XCTAssertTrue(songs.isEmpty)
        XCTAssertFalse(requestMade, "No network request should be made for empty input")
    }

    func test_searchSongs_whitespaceArtist_returnsEmptyWithoutNetworkCall() async throws {
        var requestMade: Bool = false
        MockURLProtocol.requestHandler = { _ in
            requestMade = true
            return (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 1))
        }

        let songs: [Song] = try await makeService().searchSongs(for: "   ")

        XCTAssertTrue(songs.isEmpty)
        XCTAssertFalse(requestMade, "No network request should be made for whitespace-only input")
    }

    // MARK: - Decoding Error

    func test_searchSongs_malformedJSON_throwsDecodingFailure() async {
        let sut: NetworkService = makeService()
        MockURLProtocol.requestHandler = { _ in
            (NetworkServiceTests.okResponse(), Data("not valid json".utf8))
        }

        do {
            _ = try await sut.searchSongs(for: "Beatles")
            XCTFail("Expected a throw")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .decodingFailure)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - Request Construction

    func test_searchSongs_includesArtistTermInRequestURL() async throws {
        var capturedURL: URL?
        MockURLProtocol.requestHandler = { request in
            capturedURL = request.url
            return (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 1))
        }

        _ = try await makeService().searchSongs(for: "Beatles")

        XCTAssertTrue(
            capturedURL?.absoluteString.contains("Beatles") == true,
            "URL should contain the search term"
        )
    }

    func test_searchSongs_requestTargetsItunesAPI() async throws {
        var capturedURL: URL?
        MockURLProtocol.requestHandler = { request in
            capturedURL = request.url
            return (NetworkServiceTests.okResponse(), try NetworkServiceTests.encodedSongs(count: 1))
        }

        _ = try await makeService().searchSongs(for: "test")

        XCTAssertTrue(
            capturedURL?.absoluteString.contains("itunes.apple.com/search") == true,
            "Request should target the iTunes Search API"
        )
    }
}
