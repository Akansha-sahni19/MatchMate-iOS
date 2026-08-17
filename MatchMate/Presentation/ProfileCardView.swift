import SwiftUI

struct ProfileCardView: View {
    let profile: Profile
    let onOpen: () -> Void
    let onDecision: (ProfileDecision) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                AsyncImage(url: profile.thumbnailURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.indigo.opacity(0.12).overlay(Image(systemName: "person.fill").foregroundStyle(.indigo))
                }
                .frame(width: 82, height: 82)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text("\(profile.fullName), \(profile.age)")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                    Label("\(profile.city), \(profile.country)", systemImage: "mappin.and.ellipse")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(profile.nationality + " • Member")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.indigo)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpen)
            DecisionButtons(decision: profile.decision, onDecision: onDecision)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
    }
}
