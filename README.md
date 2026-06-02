# iTunes Lookalike

A SwiftUI music search and playback app that mirrors the core experience of iTunes / Apple Music — search for an artist, browse their songs, and listen to 30-second previews, all from one clean interface.

---

## What it does

- **Search by artist** — type an artist name and results load automatically, debounced so it doesn't fire on every keystroke
- **Song list** — each row shows the album artwork, track name, artist, and album at a glance
- **Now playing indicator** — an animated sound wave appears next to whichever track is currently playing
- **Floating music player** — a persistent mini-player sits at the bottom of the screen with play/pause, previous, next, a scrubber, and elapsed/total time
- **Audio playback** — plays the 30-second preview clip provided by the iTunes Search API via `AVPlayer`
- **Auto-advance** — when a preview ends, the player automatically moves to the next track
- **Graceful edge cases** — loading spinner while fetching, empty state for no results, a retry button on network failure

---

## Tech stack

| Layer | What's used |
|---|---|
| UI | SwiftUI |
| Architecture | MVVM |
| Networking | Alamofire 5.9+ |
| Audio | AVFoundation (`AVPlayer`) |
| Reactive state | Combine |
| API | [iTunes Search API](https://itunes.apple.com/search) |
| Tests | XCTest |
| Minimum deployment | iOS 26.5 |

---

## Project structure

```
iTunes Lookalike/
│
├── Models/
│   ├── Song.swift               — Track data model + iTunesResponse wrapper
│   └── NetworkError.swift       — Typed error cases for networking
│
├── Services/
│   ├── NetworkServiceProtocol.swift  — Protocol that decouples networking from ViewModels
│   ├── NetworkService.swift          — Alamofire implementation; injectable session for tests
│   └── AudioPlayerService.swift      — AVPlayer wrapper; publishes playback state via Combine
│
├── ViewModels/
│   ├── SongListViewModel.swift  — Search, song list state, current track, next/prev logic
│   └── PlayerViewModel.swift    — Bridges AudioPlayerService to the player UI
│
├── Views/
│   ├── SongListView.swift       — Main screen: search bar + results list
│   ├── SongRowView.swift        — Individual track cell + animated sound wave indicator
│   ├── MusicPlayerView.swift    — Floating bottom player bar
│   └── EmptyStateView.swift     — Reusable placeholder for idle, empty, and error states
│
└── ContentView.swift            — Root view; composes list and player via safeAreaInset

iTunes LookalikeTests/
│
├── Mocks/
│   ├── MockNetworkService.swift — In-memory stub that conforms to NetworkServiceProtocol
│   └── MockURLProtocol.swift    — URLProtocol subclass that intercepts real HTTP requests
│
├── SongListViewModelTests.swift — Search flow, navigation, edge cases
├── PlayerViewModelTests.swift   — Playback state binding, time formatting, callbacks
├── NetworkServiceTests.swift    — URL construction, JSON decoding, error mapping
└── iTunes_LookalikeTests.swift  — Model-level sanity tests
```

---

## Getting started

### Prerequisites

- Xcode 26.5 or later
- An active internet connection (Alamofire is fetched via Swift Package Manager on first open)

### Setup

1. Clone or download the repository
2. Open `iTunes Lookalike.xcodeproj` in Xcode
3. When the project opens, Xcode will prompt to resolve packages — let it fetch Alamofire automatically, or go to **File → Packages → Resolve Package Versions** if it doesn't start on its own
4. Select a simulator or device and press **Run** (⌘R)

> **Note:** if you ever see "Missing package product 'Alamofire'", go to **File → Add Package Dependencies**, paste `https://github.com/Alamofire/Alamofire.git`, and add it to the **iTunes Lookalike** target.

---

## Running the tests

Select the **iTunes LookalikeTests** scheme (or just use **⌘U** from the main scheme) and Xcode will run all unit tests. No network connection is required — the networking tests intercept HTTP with `MockURLProtocol`.

From the command line:

```bash
xcodebuild -scheme "iTunes Lookalike" \
           -destination "platform=iOS Simulator,name=iPhone 17" \
           test
```

---

## Architecture overview

The app follows **MVVM** with a clean service layer sitting underneath:

```
View  ──observes──▶  ViewModel  ──calls──▶  Service / Protocol
 │                       │
 └── SwiftUI state        └── Combine @Published properties
```

- **Views** own zero business logic. They read from ViewModels and send user actions back.
- **ViewModels** are `@MainActor` `ObservableObject` classes. They coordinate services and expose ready-to-display state.
- **Services** are injected via protocol (`NetworkServiceProtocol`), making them easy to mock in tests without touching any view or view-model code.
- **AudioPlayerService** is a shared singleton but can be injected with a fresh instance in tests.

### Key design decisions

**Debounced search** — `onSearchTextChanged` cancels any in-flight `Task` and waits 500 ms before firing a new request, so typing quickly doesn't hammer the API.

**`safeAreaInset` for the player** — instead of a `ZStack` overlay that manually calculates padding, `ContentView` uses `.safeAreaInset(edge: .bottom)`. SwiftUI measures the player's actual height and automatically ensures the last list row is never hidden beneath it.

**URLSession injection for tests** — `NetworkService` accepts a `URLSessionConfiguration` in a convenience initialiser. Tests register `MockURLProtocol` on that configuration, which intercepts Alamofire's underlying `URLSession` requests without the test target needing to import Alamofire directly.

**`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`** — the project opts into Swift 6's approachable concurrency mode. All ViewModels and services default to `@MainActor`, and `XCTestCase` subclasses are explicitly annotated with `@MainActor` so tests can call actor-isolated APIs without `await`.

---

## API

Song data comes from Apple's public **iTunes Search API**:

```
GET https://itunes.apple.com/search?term={artist}&entity=song&media=music&limit=50
```

No API key is required. Audio previews are 30-second MP3 clips served over HTTPS, so no App Transport Security exceptions are needed.

---

## Author

Ricky Effendi
