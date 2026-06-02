//
//  PlayerViewModelTests.swift
//  iTunes LookalikeTests
//
//  Created by Ricky Effendi on 30/05/26.
//

import XCTest
@testable import iTunes_Lookalike

@MainActor
final class PlayerViewModelTests: XCTestCase {

    private func makeService() -> AudioPlayerService { AudioPlayerService() }

    // MARK: - Initial State

    func test_initialState_isCorrect() {
        let vm: PlayerViewModel = PlayerViewModel(audioService: makeService())

        XCTAssertFalse(vm.isPlaying)
        XCTAssertEqual(vm.progress, 0)
        XCTAssertEqual(vm.duration, 0)
    }

    // MARK: - Time Formatting

    func test_formattedProgress_atZero_returnsZeroColon() {
        let vm: PlayerViewModel = PlayerViewModel(audioService: makeService())
        XCTAssertEqual(vm.formattedProgress, "0:00")
    }

    func test_formattedDuration_atZero_returnsZeroColon() {
        let vm: PlayerViewModel = PlayerViewModel(audioService: makeService())
        XCTAssertEqual(vm.formattedDuration, "0:00")
    }

    // MARK: - Song Loading

    func test_loadSong_withNoPreviewURL_doesNotCrashOrStartPlayback() {
        let vm: PlayerViewModel = PlayerViewModel(audioService: makeService())
        let song: Song = Song(trackId: 1, trackName: "Track", artistName: "Artist",
                              collectionName: nil, artworkUrl100: nil, previewUrl: nil)

        vm.load(song: song)

        XCTAssertFalse(vm.isPlaying)
    }

    // MARK: - State Binding

    func test_togglePlayPause_reflectsAudioServiceState() {
        let service: AudioPlayerService = makeService()
        let vm: PlayerViewModel = PlayerViewModel(audioService: service)

        XCTAssertFalse(vm.isPlaying)

        service.play()
        XCTAssertTrue(vm.isPlaying)

        service.pause()
        XCTAssertFalse(vm.isPlaying)
    }

    func test_initialProgressAndDuration_areZero() {
        let service: AudioPlayerService = makeService()
        let vm: PlayerViewModel = PlayerViewModel(audioService: service)

        XCTAssertEqual(vm.progress, 0)
        XCTAssertEqual(vm.duration, 0)
    }

    // MARK: - Callbacks

    func test_setOnTrackEnd_callsClosureWhenTriggered() {
        let service: AudioPlayerService = makeService()
        let vm: PlayerViewModel = PlayerViewModel(audioService: service)
        var called: Bool = false

        vm.setOnTrackEnd { called = true }
        service.onTrackDidEnd?()

        XCTAssertTrue(called)
    }

    func test_setOnTrackEnd_replacesExistingClosure() {
        let service: AudioPlayerService = makeService()
        let vm: PlayerViewModel = PlayerViewModel(audioService: service)
        var firstCalled: Bool = false
        var secondCalled: Bool = false

        vm.setOnTrackEnd { firstCalled = true }
        vm.setOnTrackEnd { secondCalled = true }
        service.onTrackDidEnd?()

        XCTAssertFalse(firstCalled)
        XCTAssertTrue(secondCalled)
    }
}
