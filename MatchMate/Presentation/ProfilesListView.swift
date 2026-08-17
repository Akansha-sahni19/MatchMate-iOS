import SwiftUI

struct ProfilesListView: View {
    @ObservedObject var viewModel: ProfilesViewModel
    @State private var path = NavigationPath()

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
            NavigationStack(path: $path) {
                Group {
                    if case .loading = viewModel.state, viewModel.profiles.isEmpty {
                        ProgressView("Finding compatible profiles…")
                    } else if case .failed(let message) = viewModel.state, viewModel.profiles.isEmpty {
                        ContentUnavailableView {
                            Label("Profiles unavailable", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text(message)
                        } actions: {
                            Button("Try again") { Task { await viewModel.loadMore() } }
                        }
                    } else {
                        profileList
                    }
                }
                .toolbar(.hidden, for: .navigationBar)
                .task { await viewModel.loadIfNeeded() }
            }
        }
    }

    private var profileList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                Text("MatchMate")
                    .font(.largeTitle.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.bottom, 4)
                if let notice = viewModel.notice {
                    Label(notice, systemImage: "wifi.slash")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
                ForEach(viewModel.profiles) { profile in
                    ProfileCardView(profile: profile, onOpen: { path.append(profile.id) }) {
                        viewModel.decide($0, for: profile.id)
                    }
                    .padding(.horizontal)
                }
                loadMoreRow
            }
            .padding(.vertical)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationDestination(for: String.self) { id in
            ProfileDetailView(profileID: id, viewModel: viewModel)
        }
    }

    @ViewBuilder private var loadMoreRow: some View {
        if viewModel.state == .loadingMore {
            ProgressView().padding()
        } else {
            Button("Load more") { Task { await viewModel.loadMore() } }
                .buttonStyle(.bordered)
                .padding(.vertical, 8)
        }
    }
}
