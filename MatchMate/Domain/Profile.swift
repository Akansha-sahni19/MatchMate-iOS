import Foundation

enum ProfileDecision: String, Codable, CaseIterable, Sendable {
    case pending
    case accepted
    case declined

    var title: String {
        switch self {
        case .pending: "Pending"
        case .accepted: "Accepted"
        case .declined: "Declined"
        }
    }
}

struct Profile: Identifiable, Equatable, Sendable {
    let id: String
    let fullName: String
    let age: Int
    let city: String
    let country: String
    let email: String
    let phone: String
    let nationality: String
    let registeredDate: Date
    let photoURL: URL?
    let thumbnailURL: URL?
    let page: Int
    var decision: ProfileDecision
}

struct ProfilePage: Sendable {
    let profiles: [Profile]
    let page: Int
}
