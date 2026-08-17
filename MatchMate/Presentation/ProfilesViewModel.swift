import Foundation
import Combine

@MainActor
final class ProfilesViewModel: ObservableObject {
    enum LoadState: Equatable {
        case idle
        case loading
        case loadingMore
        case failed(String)
    }

    @Published private(set) var profiles: [Profile] = []
    @Published private(set) var state: LoadState = .idle
    @Published private(set) var notice: String?

    private let api: RandomUserAPI
    private let repository: ProfileRepository
    private var nextPage = 1
    private var hasLoaded = false

    init(api: RandomUserAPI, repository: ProfileRepository) {
        self.api = api
        self.repository = repository
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        do {
            profiles = try repository.cachedProfiles()
            nextPage = (profiles.map(\.page).max() ?? 0) + 1
        } catch {
            notice = "Couldn’t read saved profiles. \(error.localizedDescription)"
        }
        await loadMore()
    }

    func loadMore() async {
        guard state != .loading && state != .loadingMore else { return }
        state = profiles.isEmpty ? .loading : .loadingMore
        do {
            let page = try await api.profiles(page: nextPage, results: 10)
            try repository.save(page.profiles)
            merge(page.profiles)
            nextPage += 1
            state = .idle
            notice = nil
        } catch {
            state = profiles.isEmpty ? .failed(error.localizedDescription) : .idle
            if !profiles.isEmpty { notice = "Showing saved profiles. Couldn’t load more right now." }
        }
    }

    func decision(for id: String) -> ProfileDecision {
        profiles.first(where: { $0.id == id })?.decision ?? .pending
    }

    func profile(with id: String) -> Profile? {
        profiles.first(where: { $0.id == id })
    }

    func decide(_ decision: ProfileDecision, for id: String) {
        guard let index = profiles.firstIndex(where: { $0.id == id }) else { return }
        let previous = profiles[index].decision
        profiles[index].decision = decision
        do {
            try repository.setDecision(decision, for: id)
            notice = nil
        } catch {
            profiles[index].decision = previous
            notice = "Couldn’t save your decision. Please try again."
        }
    }

    private func merge(_ incoming: [Profile]) {
        for profile in incoming where !profiles.contains(where: { $0.id == profile.id }) {
            profiles.append(profile)
        }
        profiles.sort { $0.page == $1.page ? $0.fullName < $1.fullName : $0.page < $1.page }
    }
}
