//
//  NetworkService.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation
import Alamofire

final class NetworkService: NetworkServiceProtocol {
    static let shared: NetworkService = NetworkService()

    private let session: Session

    init(session: Session = .default) {
        self.session = session
    }

    convenience init(configuration: URLSessionConfiguration) {
        self.init(session: Session(configuration: configuration))
    }

    func searchSongs(for artist: String) async throws -> [Song] {
        let trimmed: String = artist.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return [] }

        let params: Parameters = [
            "term":   trimmed,
            "entity": "song",
            "media":  "music",
            "limit":  50
        ]

        let response: DataResponse<Data, AFError> = await session
            .request("https://itunes.apple.com/search", parameters: params)
            .serializingData()
            .response

        switch response.result {
        case .success(let data):
            do {
                let itunes: iTunesResponse = try JSONDecoder().decode(iTunesResponse.self, from: data)
                guard !itunes.results.isEmpty else { throw NetworkError.noResults }
                return itunes.results
            } catch is DecodingError {
                throw NetworkError.decodingFailure
            }

        case .failure(let error):
            if let urlError = error.underlyingError as? URLError {
                switch urlError.code {
                case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                    throw NetworkError.noInternet
                default:
                    throw NetworkError.networkFailure(urlError.localizedDescription)
                }
            }
            throw NetworkError.networkFailure(error.localizedDescription)
        }
    }
}
