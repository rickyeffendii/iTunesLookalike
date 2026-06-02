//
//  SongListViewModel.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation
import Combine

enum ViewState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

@MainActor
final class SongListViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published private(set) var songs: [Song] = []
    @Published private(set) var viewState: ViewState = .idle
    @Published private(set) var currentSong: Song?

    private let networkService: NetworkServiceProtocol
    private var searchTask: Task<Void, Never>?

    init(networkService: NetworkServiceProtocol? = nil) {
        self.networkService = networkService ?? NetworkService.shared
    }

    func onSearchTextChanged(_ text: String) {
        searchTask?.cancel()
        let trimmed: String = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            songs = []
            viewState = .idle
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            await fetchSongs(for: trimmed)
        }
    }

    func fetchSongs(for artist: String) async {
        viewState = .loading
        do {
            let results: [Song] = try await networkService.searchSongs(for: artist)
            songs = results
            viewState = .loaded
        } catch let error as NetworkError {
            songs = []
            viewState = error == .noResults ? .empty : .error(error.localizedDescription)
        } catch {
            songs = []
            viewState = .error(error.localizedDescription)
        }
    }

    func selectSong(_ song: Song) {
        currentSong = song
    }

    func playNext() {
        guard let idx = currentIndex(), idx + 1 < songs.count else { return }
        currentSong = songs[idx + 1]
    }

    func playPrevious() {
        guard let idx = currentIndex(), idx > 0 else { return }
        currentSong = songs[idx - 1]
    }

    var hasNext: Bool {
        guard let idx = currentIndex() else { return false }
        return idx + 1 < songs.count
    }

    var hasPrevious: Bool {
        guard let idx = currentIndex() else { return false }
        return idx > 0
    }

    private func currentIndex() -> Int? {
        guard let current = currentSong else { return nil }
        return songs.firstIndex(where: { $0.id == current.id })
    }
}
