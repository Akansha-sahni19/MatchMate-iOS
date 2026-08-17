import SwiftUI

struct DecisionButtons: View {
    let decision: ProfileDecision
    let onDecision: (ProfileDecision) -> Void

    var body: some View {
        if decision == .pending {
            HStack(spacing: 10) {
                Button { onDecision(.declined) } label: {
                    Label("Decline", systemImage: "xmark")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(OutlinedDecisionButtonStyle(tint: .red))

                Button { onDecision(.accepted) } label: {
                    Label("Accept", systemImage: "heart.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(FilledDecisionButtonStyle())
            }
        } else {
            Label(decision == .accepted ? "Accepted" : "Declined",
                  systemImage: decision == .accepted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(decision == .accepted ? .green : .red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background((decision == .accepted ? Color.green : Color.red).opacity(0.10), in: Capsule())
        }
    }
}

private struct FilledDecisionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 11)
            .background(Color.indigo.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
    }
}

private struct OutlinedDecisionButtonStyle: ButtonStyle {
    let tint: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.vertical, 10)
            .overlay(Capsule().stroke(tint.opacity(configuration.isPressed ? 0.45 : 0.8), lineWidth: 1))
    }
}
