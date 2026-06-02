//
//  MockNetworkService.swift
//  iTunes LookalikeTests
//
//  Created by Ricky Effendi on 30/05/26.
//

@testable import iTunes_Lookalike
import Foundation

final class MockNetworkService: NetworkServiceProtocol {
    var stubbedResult: Result<[Song], Error> = .success([])
    var callCount: Int = 0
    var lastQuery: String?

    func searchSongs(for artist: String) async throws -> [Song] {
        callCount += 1
        lastQuery = artist
        return try stubbedResult.get()
    }
}
