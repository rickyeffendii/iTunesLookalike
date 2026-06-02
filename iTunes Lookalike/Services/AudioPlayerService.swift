//
//  AudioPlayerService.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import AVFoundation
import Combine

@MainActor
final class AudioPlayerService: ObservableObject {
    static let shared: AudioPlayerService = AudioPlayerService()

    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var currentProgress: Double = 0
    @Published private(set) var duration: Double = 0

    var onTrackDidEnd: (() -> Void)?

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var cancellables: Set<AnyCancellable> = Set<AnyCancellable>()

    init() {
        // No - implementation
    }

    func load(url: URL) {
        stop()
        let item: AVPlayerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        observeDuration(item: item)
        addTimeObserver()
        observeItemEnd(item: item)
    }

    func play() {
        player?.play()
        isPlaying = true
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func togglePlayPause() {
        isPlaying ? pause() : play()
    }

    func seek(to progress: Double) {
        guard let player, duration > 0 else { return }
        let clamped: Double = max(0, min(1, progress))
        let time: CMTime = CMTime(seconds: clamped * duration, preferredTimescale: 600)
        player.seek(to: time)
    }

    func stop() {
        removeTimeObserver()
        player?.pause()
        player = nil
        isPlaying = false
        currentProgress = 0
        duration = 0
        cancellables.removeAll()
    }

    private func observeDuration(item: AVPlayerItem) {
        item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard status == .readyToPlay else { return }
                let secs: Double = item.duration.seconds
                self?.duration = secs.isNaN || secs.isInfinite ? 0 : secs
            }
            .store(in: &cancellables)
    }

    private func addTimeObserver() {
        let interval: CMTime = CMTime(seconds: 0.05, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(
            forInterval: interval,
            queue: .main
        ) { [weak self] time in
            MainActor.assumeIsolated {
                guard let self, self.duration > 0 else { return }
                self.currentProgress = time.seconds / self.duration
            }
        }
    }

    private func observeItemEnd(item: AVPlayerItem) {
        NotificationCenter.default
            .publisher(for: .AVPlayerItemDidPlayToEndTime, object: item)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.isPlaying = false
                self.currentProgress = 0
                self.player?.seek(to: .zero)
                self.onTrackDidEnd?()
            }
            .store(in: &cancellables)
    }

    private func removeTimeObserver() {
        if let obs = timeObserver {
            player?.removeTimeObserver(obs)
            timeObserver = nil
        }
    }
}
