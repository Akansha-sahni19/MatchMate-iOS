import Foundation
import SwiftData

@MainActor
protocol ProfileRepository {
    func cachedProfiles() throws -> [Profile]
    func save(_ profiles: [Profile]) throws
    func setDecision(_ decision: ProfileDecision, for profileID: String) throws
}

@MainActor
final class SwiftDataProfileRepository: ProfileRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func cachedProfiles() throws -> [Profile] {
        let descriptor = FetchDescriptor<ProfileRecord>(sortBy: [SortDescriptor(\ProfileRecord.page), SortDescriptor(\ProfileRecord.fullName)])
        return try context.fetch(descriptor).map(\.domain)
    }

    func save(_ profiles: [Profile]) throws {
        for profile in profiles {
            let id = profile.id
            let descriptor = FetchDescriptor<ProfileRecord>(predicate: #Predicate { $0.id == id })
            if let existing = try context.fetch(descriptor).first {
                existing.update(from: profile)
            } else {
                context.insert(ProfileRecord(profile: profile))
            }
        }
        try context.save()
    }

    func setDecision(_ decision: ProfileDecision, for profileID: String) throws {
        let descriptor = FetchDescriptor<ProfileRecord>(predicate: #Predicate { $0.id == profileID })
        guard let record = try context.fetch(descriptor).first else { return }
        record.decisionRawValue = decision.rawValue
        try context.save()
    }
}
