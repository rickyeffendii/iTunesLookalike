//
//  SongListViewModelTests.swift
//  iTunes LookalikeTests
//
//  Created by Ricky Effendi on 30/05/26.
//

import XCTest
@testable import iTunes_Lookalike

@MainActor
final class SongListViewModelTests: XCTestCase {

    private func makeSong(id: Int = 1, name: String = "Track", artist: String = "Artist") -> Song {
        Song(trackId: id, trackName: name, artistName: artist,
             collectionName: "Album", artworkUrl100: nil, previewUrl: nil)
    }

    // MARK: - Search

    func test_searchSuccess_populatesSongsAndSetsLoadedState() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .success([makeSong(id: 1), makeSong(id: 2)])

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "Beatles")

        XCTAssertEqual(vm.songs.count, 2)
        XCTAssertEqual(vm.viewState, .loaded)
        XCTAssertEqual(mock.lastQuery, "Beatles")
    }

    func test_searchNoResults_setsEmptyState() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .failure(NetworkError.noResults)

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "xyzunknown")

        XCTAssertTrue(vm.songs.isEmpty)
        XCTAssertEqual(vm.viewState, .empty)
    }

    func test_searchNetworkFailure_setsErrorState() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .failure(NetworkError.noInternet)

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "Beatles")

        XCTAssertTrue(vm.songs.isEmpty)
        if case .error = vm.viewState { } else {
            XCTFail("Expected .error state, got \(vm.viewState)")
        }
    }

    func test_multipleSearches_callServiceEachTime() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .success([makeSong()])

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "First")
        await vm.fetchSongs(for: "Second")

        XCTAssertEqual(mock.callCount, 2)
        XCTAssertEqual(vm.viewState, .loaded)
    }

    func test_onSearchTextChangedWithEmptyText_resetsToIdle() {
        let vm: SongListViewModel = SongListViewModel(networkService: MockNetworkService())
        vm.searchText = "artist"
        vm.onSearchTextChanged("")

        XCTAssertEqual(vm.viewState, .idle)
        XCTAssertTrue(vm.songs.isEmpty)
    }

    // MARK: - Navigation

    func test_playNext_advancesToNextSong() async {
        let mock: MockNetworkService = MockNetworkService()
        let songs: [Song] = [makeSong(id: 1), makeSong(id: 2), makeSong(id: 3)]
        mock.stubbedResult = .success(songs)

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "any")
        vm.selectSong(songs[0])

        vm.playNext()

        XCTAssertEqual(vm.currentSong?.id, 2)
    }

    func test_playPrevious_goesBackToPreviousSong() async {
        let mock: MockNetworkService = MockNetworkService()
        let songs: [Song] = [makeSong(id: 1), makeSong(id: 2)]
        mock.stubbedResult = .success(songs)

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "any")
        vm.selectSong(songs[1])

        vm.playPrevious()

        XCTAssertEqual(vm.currentSong?.id, 1)
    }

    func test_playNextAtLastSong_doesNotAdvance() async {
        let mock: MockNetworkService = MockNetworkService()
        let songs: [Song] = [makeSong(id: 1), makeSong(id: 2)]
        mock.stubbedResult = .success(songs)

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "any")
        vm.selectSong(songs[1])

        vm.playNext()

        XCTAssertEqual(vm.currentSong?.id, 2)
    }

    func test_hasNext_falseAtLastSong() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .success([makeSong(id: 1)])

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "any")
        vm.selectSong(vm.songs[0])

        XCTAssertFalse(vm.hasNext)
        XCTAssertFalse(vm.hasPrevious)
    }

    func test_hasPrevious_falseAtFirstSong() async {
        let mock: MockNetworkService = MockNetworkService()
        mock.stubbedResult = .success([makeSong(id: 1), makeSong(id: 2)])

        let vm: SongListViewModel = SongListViewModel(networkService: mock)
        await vm.fetchSongs(for: "any")
        vm.selectSong(vm.songs[0])

        XCTAssertFalse(vm.hasPrevious)
        XCTAssertTrue(vm.hasNext)
    }

    func test_selectSong_setsCurrentSong() {
        let vm: SongListViewModel = SongListViewModel(networkService: MockNetworkService())
        let song: Song = makeSong(id: 99)

        vm.selectSong(song)

        XCTAssertEqual(vm.currentSong?.id, 99)
    }
}
