# MatchMate

A small SwiftUI matrimonial-style profile browser built as an iOS coding assignment. It starts with ten stable profiles from Random User and can continue loading subsequent API pages.

## Run it

1. Open `MatchMate.xcodeproj` in Xcode 16 or later.
2. Select the **MatchMate** scheme and an iOS 17+ simulator or device.
3. Run. The project has no third-party dependencies.

## Architecture

```
SwiftUI views → ProfilesViewModel → RandomUserAPI / ProfileRepository → URLSession / SwiftData
```

- Views are intentionally simple: they render view-model state and forward user actions.
- `ProfilesViewModel` owns pagination, user-visible load state, and optimistic decision updates.
- `RandomUserService` is the small API boundary around `URLSession` and async/await.
- `SwiftDataProfileRepository` is the single persistence boundary. Both list and detail use the same view model, so the in-memory state and the saved profile id stay aligned.

## Persistence and offline behaviour

I chose **SwiftData** because this is an iOS 17+ SwiftUI app and its `ModelContext` gives a compact, native local database layer without sacrificing a repository boundary. Each profile is keyed by `login.uuid`; decisions are stored as a raw enum value on that one record.

At launch the app reads cached profiles before attempting the next API page. If the request fails, cached profiles remain usable and decisions are still written to SwiftData. A small offline notice explains that more profiles could not be retrieved. New API data does not overwrite an existing decision.

## Pagination and decision sync

`nextPage` begins at page 1 on a fresh install, then advances only after a successful request. After a relaunch it continues after the highest cached page. The “Load more” control is explicit pagination rather than a pretend static list.

Detail receives a profile id and observes the same `ProfilesViewModel` as the list. A decision updates that object immediately, persists through the repository, and is therefore already reflected when navigating back.

## Tests

`ProfilesViewModelTests` covers cached-plus-network loading and decision persistence using fake API and repository dependencies. Run with **Product → Test** or `xcodebuild test`.

## Known gaps / trade-offs

- The assignment uses remote photos directly from Random User, so image display needs connectivity on a first view; profile data and decisions work from the local database offline.
- There is no retry backoff or pull-to-refresh, to keep the app deliberately small.
- App icon and localization are omitted for assignment scope.

## Rough effort

Approximately 5–6 hours for implementation, persistence/error paths, test coverage, and polish.
