import SwiftUI
import SwiftData

@main
struct MatchMateApp: App {
    private let modelContainer: ModelContainer
    @StateObject private var viewModel: ProfilesViewModel

    init() {
        do {
            let container = try ModelContainer(for: ProfileRecord.self)
            modelContainer = container
            let repository = SwiftDataProfileRepository(context: container.mainContext)
            _viewModel = StateObject(wrappedValue: ProfilesViewModel(api: RandomUserService(), repository: repository))
        } catch {
            fatalError("Unable to set up local storage: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ProfilesListView(viewModel: viewModel)
        }
        .modelContainer(modelContainer)
    }
}
