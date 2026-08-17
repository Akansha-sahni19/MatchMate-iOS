## Run it

1. Open `MatchMate.xcodeproj` in Xcode 16+.
2. Select the **MatchMate** scheme and an iOS 17+ simulator or device.
3. Run. No third-party dependencies.

## Architecture

SwiftUI views → `ProfilesViewModel` → `RandomUserService` / `SwiftDataProfileRepository` → `URLSession` / SwiftData

Views stay dumb — they render view-model state and forward actions. `ProfilesViewModel` owns pagination, load state, and decision updates. `RandomUserService` wraps `URLSession` with async/await. `SwiftDataProfileRepository` is the one persistence boundary, shared between the list and detail screens so state never drifts between them.

## Persistence

Used SwiftData since this targets iOS 17+ and it gives a native local store without giving up a repository boundary. Each profile is keyed by `login.uuid`; a like/pass decision is stored as a raw enum on that record.

On launch, cached profiles load before the next API page is requested. If the network call fails, cached profiles and decisions still work — an offline notice explains that new profiles couldn't be fetched. Incoming API data never overwrites a decision that's already been made.

## Pagination

Starts at page 1 on a fresh install and advances only after a successful request, so a relaunch resumes from the highest cached page rather than restarting. "Load more" is explicit rather than an infinite scroll pretending to be one.

The detail view observes the same `ProfilesViewModel` as the list via profile id, so a decision made in detail is reflected immediately on the list without a separate refresh.

## Tests

`ProfilesViewModelTests` covers cached+network loading and decision persistence against fake API/repository dependencies. Run via **Product → Test** or `xcodebuild test`.

## Notes

Photos load from Random User directly, so images need connectivity on first view even though profile data and decisions work offline. Pull-to-refresh, retry backoff, app icon, and localization were left out to keep scope tight for the assignment.
