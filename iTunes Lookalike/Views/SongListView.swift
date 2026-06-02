//
//  SongListView.swift
//  iTunes Lookalike
//
//  Created by Ricky Effendi on 30/05/26.
//

import SwiftUI

struct SongListView: View {
    @ObservedObject var listVM: SongListViewModel
    @ObservedObject var playerVM: PlayerViewModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                Divider()
                content
                    .padding(.bottom, listVM.currentSong == nil ? 0 : 200)
            }
            .navigationTitle("Music")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isSearchFocused = false }
                }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search artist...", text: $listVM.searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .focused($isSearchFocused)
                .onSubmit {
                    isSearchFocused = false
                    Task { await listVM.fetchSongs(for: listVM.searchText) }
                }
                .onChange(of: listVM.searchText) { _, new in
                    listVM.onSearchTextChanged(new)
                }
            if !listVM.searchText.isEmpty {
                Button {
                    listVM.searchText = ""
                    listVM.onSearchTextChanged("")
                    isSearchFocused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var content: some View {
        switch listVM.viewState {
        case .idle:
            EmptyStateView(
                icon: "music.note.list",
                title: "Find Music",
                message: "Search for an artist to discover their songs"
            )
            .contentShape(Rectangle())
            .onTapGesture { isSearchFocused = false }

        case .loading:
            loadingView
                .contentShape(Rectangle())
                .onTapGesture { isSearchFocused = false }

        case .loaded:
            songList

        case .empty:
            EmptyStateView(
                icon: "magnifyingglass",
                title: "No Results",
                message: "No songs found for \"\(listVM.searchText)\""
            )
            .contentShape(Rectangle())
            .onTapGesture { isSearchFocused = false }

        case .error(let msg):
            EmptyStateView(
                icon: "wifi.slash",
                title: "Something Went Wrong",
                message: msg,
                actionTitle: "Retry"
            ) {
                Task { await listVM.fetchSongs(for: listVM.searchText) }
            }
            .contentShape(Rectangle())
            .onTapGesture { isSearchFocused = false }
        }
    }

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView("Loading…")
                .progressViewStyle(.circular)
            Spacer()
        }
    }

    private var songList: some View {
        List(listVM.songs) { song in
            SongRowView(
                song: song,
                isPlaying: listVM.currentSong?.id == song.id && playerVM.isPlaying,
                isSelected: listVM.currentSong?.id == song.id
            )
            .contentShape(Rectangle())
            .onTapGesture {
                isSearchFocused = false
                listVM.selectSong(song)
            }
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            .listRowSeparatorTint(.secondary.opacity(0.25))
        }
        .listStyle(.plain)
        .scrollDismissesKeyboard(.immediately)
    }
}
