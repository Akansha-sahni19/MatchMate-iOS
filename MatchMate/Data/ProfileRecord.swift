import Foundation
import SwiftData

@Model
final class ProfileRecord {
    @Attribute(.unique) var id: String
    var fullName: String
    var age: Int
    var city: String
    var country: String
    var email: String
    var phone: String
    var nationality: String
    var registeredDate: Date
    var photoURL: String?
    var thumbnailURL: String?
    var page: Int
    var decisionRawValue: String

    init(profile: Profile) {
        id = profile.id
        fullName = profile.fullName
        age = profile.age
        city = profile.city
        country = profile.country
        email = profile.email
        phone = profile.phone
        nationality = profile.nationality
        registeredDate = profile.registeredDate
        photoURL = profile.photoURL?.absoluteString
        thumbnailURL = profile.thumbnailURL?.absoluteString
        page = profile.page
        decisionRawValue = profile.decision.rawValue
    }

    func update(from profile: Profile) {
        fullName = profile.fullName
        age = profile.age
        city = profile.city
        country = profile.country
        email = profile.email
        phone = profile.phone
        nationality = profile.nationality
        registeredDate = profile.registeredDate
        photoURL = profile.photoURL?.absoluteString
        thumbnailURL = profile.thumbnailURL?.absoluteString
        page = profile.page
    }

    var domain: Profile {
        Profile(id: id, fullName: fullName, age: age, city: city, country: country,
                email: email, phone: phone, nationality: nationality, registeredDate: registeredDate,
                photoURL: photoURL.flatMap(URL.init(string:)), thumbnailURL: thumbnailURL.flatMap(URL.init(string:)),
                page: page, decision: ProfileDecision(rawValue: decisionRawValue) ?? .pending)
    }
}
