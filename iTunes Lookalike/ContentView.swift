//
//  ContentView.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var listVM: SongListViewModel = SongListViewModel()
    @StateObject private var playerVM: PlayerViewModel = PlayerViewModel()

    var body: some View {
        SongListView(listVM: listVM, playerVM: playerVM)
            .padding(.bottom, 0)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if listVM.currentSong != nil {
                    MusicPlayerView(listVM: listVM, playerVM: playerVM)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(duration: 0.3), value: listVM.currentSong != nil)
            .onChange(of: listVM.currentSong) { _, song in
                guard let song else { return }
                playerVM.load(song: song)
                playerVM.setOnTrackEnd { listVM.playNext() }
            }
    }
}

#Preview {
    ContentView()
}
