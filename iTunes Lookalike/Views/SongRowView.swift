//
//  SongRowView.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import SwiftUI

struct SongRowView: View {
    let song: Song
    let isPlaying: Bool
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            artwork
            info
            Spacer(minLength: 8)
            indicator
        }
        .padding(.vertical, 4)
    }

    private var artwork: some View {
        AsyncImage(url: song.artworkURL) { phase in
            switch phase {
            case .success(let image):
                image.resizable().aspectRatio(contentMode: .fill)
            case .failure:
                placeholderArtwork
            case .empty:
                Color.secondary.opacity(0.15)
                    .overlay { ProgressView().scaleEffect(0.6) }
            @unknown default:
                placeholderArtwork
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var placeholderArtwork: some View {
        Color.secondary.opacity(0.15)
            .overlay {
                Image(systemName: "music.note")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(song.trackName)
                .font(.body)
                .fontWeight(isSelected ? .semibold : .regular)
                .lineLimit(1)
            Text(song.artistName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(song.albumName)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var indicator: some View {
        if isPlaying {
            SoundWaveView()
                .foregroundStyle(.tint)
                .frame(width: 22, height: 22)
        } else if isSelected {
            Image(systemName: "waveform")
                .font(.subheadline)
                .foregroundStyle(.tint)
        }
    }
}

struct SoundWaveView: View {
    @State private var animating: Bool = false

    private let heights: [(CGFloat, CGFloat)] = [(6, 18), (10, 22), (6, 14)]

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(Array(heights.enumerated()), id: \.offset) { idx, h in
                RoundedRectangle(cornerRadius: 1.5)
                    .frame(width: 3.5, height: animating ? h.1 : h.0)
                    .animation(
                        .easeInOut(duration: 0.35 + Double(idx) * 0.08)
                            .repeatForever(autoreverses: true),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
        .onDisappear { animating = false }
    }
}
