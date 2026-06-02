//
//  MusicPlayerView.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import SwiftUI

struct MusicPlayerView: View {
    @ObservedObject var listVM: SongListViewModel
    @ObservedObject var playerVM: PlayerViewModel

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            VStack(spacing: 10) {
                nowPlaying
                progressBar
                controls
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom)
        }
        .background(.regularMaterial)
        .ignoresSafeArea(edges: .bottom)
    }

    private var nowPlaying: some View {
        HStack(spacing: 12) {
            AsyncImage(url: listVM.currentSong?.artworkURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().aspectRatio(contentMode: .fill)
                default:
                    Color.secondary.opacity(0.2)
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(listVM.currentSong?.trackName ?? "")
                    .font(.subheadline).fontWeight(.semibold)
                    .lineLimit(1)
                Text(listVM.currentSong?.artistName ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
        }
    }

    private var progressBar: some View {
        VStack(spacing: 2) {
            Slider(
                value: Binding(
                    get: { playerVM.progress },
                    set: { playerVM.seek(to: $0) }
                )
            )
            .tint(.primary)

            HStack {
                Text(playerVM.formattedProgress)
                Spacer()
                Text(playerVM.formattedDuration)
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
        }
    }

    private var controls: some View {
        HStack(spacing: 44) {
            Button { listVM.playPrevious() } label: {
                Image(systemName: "backward.fill")
                    .font(.title2)
                    .foregroundStyle(listVM.hasPrevious ? .primary : .quaternary)
            }
            .disabled(!listVM.hasPrevious)

            Button { playerVM.togglePlayPause() } label: {
                Image(systemName: playerVM.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(.primary)
            }

            Button { listVM.playNext() } label: {
                Image(systemName: "forward.fill")
                    .font(.title2)
                    .foregroundStyle(listVM.hasNext ? .primary : .quaternary)
            }
            .disabled(!listVM.hasNext)
        }
    }
}
