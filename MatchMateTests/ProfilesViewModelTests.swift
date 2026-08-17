import XCTest
@testable import MatchMate

@MainActor
final class ProfilesViewModelTests: XCTestCase {
    func testLoadReadsCacheThenFetchesNextPage() async {
        let cached = makeProfile(id: "cached", page: 1)
        let remote = makeProfile(id: "remote", page: 2)
        let repository = InMemoryProfileRepository(profiles: [cached])
        let viewModel = ProfilesViewModel(api: FakeAPI(page: ProfilePage(profiles: [remote], page: 2)), repository: repository)

        await viewModel.loadIfNeeded()

        XCTAssertEqual(viewModel.profiles.map(\.id), ["cached", "remote"])
    }

    func testDecisionUpdatesMemoryAndPersistence() async {
        let profile = makeProfile(id: "one", page: 1)
        let repository = InMemoryProfileRepository(profiles: [profile])
        let viewModel = ProfilesViewModel(api: FakeAPI(page: ProfilePage(profiles: [], page: 1)), repository: repository)

        await viewModel.loadIfNeeded()
        viewModel.decide(.accepted, for: "one")

        XCTAssertEqual(viewModel.decision(for: "one"), .accepted)
        XCTAssertEqual(repository.decision(for: "one"), .accepted)
    }

    private func makeProfile(id: String, page: Int) -> Profile {
        Profile(id: id, fullName: "Taylor Smith", age: 29, city: "Pune", country: "India", email: "taylor@example.com", phone: "123", nationality: "IN", registeredDate: .now, photoURL: nil, thumbnailURL: nil, page: page, decision: .pending)
    }
}

@MainActor private final class InMemoryProfileRepository: ProfileRepository {
    private var storage: [Profile]
    init(profiles: [Profile]) { storage = profiles }
    func cachedProfiles() throws -> [Profile] { storage }
    func save(_ profiles: [Profile]) throws { storage.append(contentsOf: profiles.filter { incoming in !storage.contains(where: { $0.id == incoming.id }) }) }
    func setDecision(_ decision: ProfileDecision, for profileID: String) throws { storage[storage.firstIndex { $0.id == profileID }!].decision = decision }
    func decision(for id: String) -> ProfileDecision? { storage.first { $0.id == id }?.decision }
}

private final class FakeAPI: RandomUserAPI {
    let page: ProfilePage
    init(page: ProfilePage) { self.page = page }
    func profiles(page: Int, results: Int) async throws -> ProfilePage { self.page }
}
