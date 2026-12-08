# MovieDB

An iOS app for browsing movies from [The Movie Database (TMDB)](https://www.themoviedb.org/) by genre, with movie details, user reviews and YouTube trailers.

**Swift 6 · SwiftUI + UIKit navigation · VIPER · iOS 17+ · iPhone (portrait)**

| Genres | Movies | Detail | Error state |
|---|---|---|---|
| ![](docs/screenshots/genres.png) | ![](docs/screenshots/movies.png) | ![](docs/screenshots/detail.png) | ![](docs/screenshots/error.png) |

---

## Setup

1. Clone the repository.
2. Create your secrets file from the template:
   ```bash
   cp Secrets.example.xcconfig Secrets.xcconfig
   ```
3. Open `Secrets.xcconfig` and replace `your_token_here` with your TMDB **API Read Access Token**
   (TMDB → Settings → API → *API Read Access Token*, not the shorter v3 API key).
4. Open `MovieDB.xcodeproj`. Swift Package Manager will fetch Kingfisher automatically.
5. Run the **MovieDB** scheme on an iPhone simulator or device.

> `Secrets.xcconfig` is git-ignored, so the token never ends up in the repository.
> Debug builds assert at launch if the token is missing.
>
> The YouTube player is more reliable on a real device than in the Simulator.

---

## Features

| # | User story | Implementation |
|---|---|---|
| 1 | List of official genres | Genre list, sorted alphabetically |
| 2 | Discover movies by genre | Poster grid, sorted by popularity, with pull-to-refresh |
| 3 | Primary movie information | Detail screen showing title, year, runtime, rating, genres, tagline and overview. The header appears instantly from the list data while the full details load. |
| 4 | User reviews | Shown inline on the detail screen, with author, avatar, rating, date and *Show more / Show less* for long reviews |
| 5 | YouTube trailer | Autoplays **muted** in a header that stays at the top while the content scrolls |
| 6 | Endless scrolling | On both the movie grid and the reviews list |
| 7 | Positive and negative cases | See [Error handling](#error-handling--negative-cases) |

---

## Architecture

Each screen is a **VIPER** module:

```
View (SwiftUI) ──▶ Presenter ──▶ Interactor ──▶ MovieService ──▶ APIClient
                       │
                       └──▶ Router (UIKit navigation)
```

| Layer | Responsibility |
|---|---|
| **View** | A SwiftUI view with no logic. It renders the Presenter's state and forwards user actions. |
| **Presenter** | `@MainActor @Observable`. Owns the screen state (`ViewState`), turns entities into **DisplayModels** and decides navigation. |
| **Interactor** | Business and data rules (e.g. sorting genres, filtering trailers). Talks to `MovieServiceProtocol`. |
| **Entity** | `Decodable` models in `Core/Models`. |
| **Router** | Builds the module (`createModule`) and pushes the next `UIHostingController` onto a `UINavigationController`. |

**Why UIKit for navigation?** The Router is the only object that owns navigation, as VIPER intends. The view never decides where to go, and in tests the Router can be replaced with a spy.

**DisplayModels:** Presenters give the views ready-to-show values (formatted dates, "2h 19m", "★ 8.4", image URLs), so the views contain no formatting logic. They're called *DisplayModel* rather than *ViewModel* to avoid confusion with MVVM.

### Project structure

```
MovieDB/
├── App/              AppDelegate, SceneDelegate
├── Core/
│   ├── Network/      APIConfig, Endpoint, APIClient, APIError, MovieService
│   ├── Models/       Genre, Movie, MovieDetail, Review, Video, PagedResponse
│   ├── Pagination/   Generic Paginator + FooterState
│   └── UI/           ViewState, FooterView, YouTubePlayerView, ReviewCard, …
└── Modules/
    ├── GenreList/
    ├── MovieList/
    └── MovieDetail/
```

### Generic `Paginator`

Endless scrolling is handled by one reusable `Paginator<Item: Identifiable>`, used for both movies and reviews:

- Loads the next page when the user is 5 items from the end.
- Allows only one request at a time.
- Removes duplicate items, because TMDB sometimes returns the same movie on two pages. If a page contains only duplicates, it loads the next page automatically.
- Ignores stale responses after a pull-to-refresh, using a generation counter.
- When paging fails, the error appears in the footer and **auto-loading stops** until the user taps Retry, so the app doesn't keep firing failing requests.
- Stops at TMDB's 500-page limit.

---

## Error handling & negative cases

All network errors map to a typed `APIError` with a user-facing message.

| Scenario | Behaviour |
|---|---|
| No internet / timeout | Full-screen error with **Retry** |
| Invalid token (401) | "Couldn't authenticate with the movie service." |
| Rate limited (429) | "Too many requests. Please wait a moment." |
| Movie not found (404) | "Movie not found" state on the detail screen |
| Paging fails mid-scroll | Loaded items stay; the footer shows the error with Retry |
| Detail sections fail | Details, trailer and reviews load **in parallel** and fail or retry **independently**. The header still appears from the list data. |
| No trailer | Backdrop with "No trailer available" |
| Embedding disabled by the uploader | "Watch on YouTube" opens the video externally |
| Empty genre / no reviews | "There are no movies in this genre yet." / "No reviews yet." |
| Missing poster, date or rating | Placeholder image, or "–" |
| HTML / Markdown in reviews | HTML is removed and inline Markdown is rendered |
| Very long reviews | Collapsed to 6 lines with *Show more* |

> **Note:** `URLSession` uses the HTTP cache (`URLCache`), so content loaded earlier can still appear when offline.
> To see the offline error state, delete the app first.

---

## Design decisions

- **Trailer and reviews live on the detail screen** instead of separate screens: one flow, no extra taps.
- **Muted autoplay:** the trailer starts right away without blasting sound. The user can turn sound on from the player.
- **The trailer stays at the top** while the content scrolls, so the user can keep watching while reading reviews. The player sits outside the `ScrollView`, so scrolling never reloads it.
- **iPhone only, portrait only:** in landscape, a full-width 16:9 trailer leaves no room for the content.
- **Long-review cut-off (250 characters or more than 6 lines)** is an estimate. SwiftUI can't measure rendered text before laying it out, so a few reviews just over the limit may show *Show more* without being cut off.
- **Trailer choice:** YouTube videos of type *Trailer* only, with official ones first.

---

## Third-party libraries

| Library | Purpose |
|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | Image downloading and memory/disk caching |

Everything else uses Apple frameworks: `URLSession`, `WKWebView` with the YouTube IFrame Player API, `Observation` and Swift Testing.

---

## Testing

**57 unit tests** written with **Swift Testing** (`@Test`, `#expect`, parameterized arguments). Run them with **⌘U**.

| Area | Tests | What's covered |
|---|---|---|
| Network | 15 | JSON decoding (including nulls and empty dates), status-code → error mapping, endpoint building and trailer filtering |
| Paginator | 13 | Paging, threshold, dedupe, duplicate-only pages, stale responses, footer error and retry, end of list, cancellation |
| Presenters | 22 | GenreList, MovieList and MovieDetail: state transitions, navigation, parallel section loading and independent retries |
| Display models | 7 | Formatting (year, runtime, rating), review cleanup, long-review detection |

**Test doubles:** a `URLProtocol` stub for network tests, JSON fixtures taken from real TMDB responses, `MockMovieService` and spy routers.

**Deliberately left out:** UI and snapshot tests, because of the 2-day time limit. The logic behind every screen is covered at the presenter level.

---

## Possible improvements

- Offline persistence (e.g. SwiftData) instead of relying on the HTTP cache
- UI and snapshot tests
- Localization
- iPad and landscape layouts
- Accessibility audit (VoiceOver labels, Dynamic Type at the largest sizes)
- SwiftLint and CI (GitHub Actions)
- SPM Modularization
