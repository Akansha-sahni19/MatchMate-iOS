import SwiftUI

struct ProfileDetailView: View {
    let profileID: String
    @ObservedObject var viewModel: ProfilesViewModel

    var body: some View {
        Group {
            if let profile = viewModel.profile(with: profileID) {
                ScrollView {
                    VStack(spacing: 22) {
                        AsyncImage(url: profile.photoURL) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 180, height: 180)
                        .background(Color.indigo.opacity(0.1), in: Circle())
                        .clipShape(Circle())

                        VStack(spacing: 5) {
                            Text("\(profile.fullName), \(profile.age)").font(.title.weight(.bold))
                            Text("\(profile.city), \(profile.country)").foregroundStyle(.secondary)
                        }

                        VStack(spacing: 0) {
                            DetailRow(icon: "envelope", title: "Email", value: profile.email)
                            DetailRow(icon: "phone", title: "Phone", value: profile.phone)
                            DetailRow(icon: "flag", title: "Nationality", value: profile.nationality)
                            DetailRow(icon: "calendar", title: "Member since", value: profile.registeredDate.formatted(date: .long, time: .omitted))
                        }
                        .background(.background, in: RoundedRectangle(cornerRadius: 16))

                        DecisionButtons(decision: profile.decision) { viewModel.decide($0, for: profile.id) }
                    }
                    .padding(20)
                }
                .background(Color(uiColor: .systemGroupedBackground))
                .toolbar(.visible, for: .navigationBar)
                .navigationTitle("Profile")
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ContentUnavailableView("Profile unavailable", systemImage: "person.crop.circle.badge.questionmark")
            }
        }
    }
}

private struct DetailRow: View {
    let icon: String; let title: String; let value: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(.indigo).frame(width: 20)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.body)
            }
            Spacer()
        }
        .padding(16)
    }
}
