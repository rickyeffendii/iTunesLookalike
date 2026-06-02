//
//  PlayerViewModel.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import Foundation
import Combine

@MainActor
final class PlayerViewModel: ObservableObject {
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var duration: Double = 0

    private let audioService: AudioPlayerService
    private var cancellables: Set<AnyCancellable> = Set<AnyCancellable>()

    init(audioService: AudioPlayerService? = nil) {
        self.audioService = audioService ?? .shared
        bind()
    }

    private func bind() {
        audioService.$isPlaying
            .assign(to: &$isPlaying)
        audioService.$currentProgress
            .assign(to: &$progress)
        audioService.$duration
            .assign(to: &$duration)
    }

    func load(song: Song) {
        guard let url = song.previewURL else { return }
        audioService.load(url: url)
        audioService.play()
    }

    func togglePlayPause() {
        audioService.togglePlayPause()
    }

    func seek(to value: Double) {
        audioService.seek(to: value)
    }

    func setOnTrackEnd(_ handler: @escaping () -> Void) {
        audioService.onTrackDidEnd = handler
    }

    var formattedProgress: String { formatTime(progress * duration) }
    var formattedDuration: String { formatTime(duration) }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total: Int = Int(seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
