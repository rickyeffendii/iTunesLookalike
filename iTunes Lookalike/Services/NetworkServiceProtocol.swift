//
//  NetworkServiceProtocol.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation

protocol NetworkServiceProtocol {
    func searchSongs(for artist: String) async throws -> [Song]
}
