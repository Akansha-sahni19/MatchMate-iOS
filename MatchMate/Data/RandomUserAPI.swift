import Foundation

protocol RandomUserAPI {
    func profiles(page: Int, results: Int) async throws -> ProfilePage
}

enum APIError: LocalizedError {
    case invalidResponse
    case serverStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: "The server returned an unexpected response."
        case .serverStatus(let code): "The server returned error \(code)."
        }
    }
}

final class RandomUserService: RandomUserAPI {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func profiles(page: Int, results: Int = 10) async throws -> ProfilePage {
        var components = URLComponents(string: "https://randomuser.me/api/")!
        components.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "results", value: String(results)),
            URLQueryItem(name: "seed", value: "matchmate")
        ]

        let (data, response) = try await session.data(from: components.url!)
        guard let httpResponse = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(httpResponse.statusCode) else { throw APIError.serverStatus(httpResponse.statusCode) }

        let payload = try JSONDecoder.randomUser.decode(RandomUserResponse.self, from: data)
        return ProfilePage(profiles: payload.results.map { $0.profile(page: page) }, page: payload.info.page)
    }
}

private struct RandomUserResponse: Decodable {
    let results: [RandomUser]
    let info: PageInfo

    struct PageInfo: Decodable { let page: Int }
}

private struct RandomUser: Decodable {
    struct Name: Decodable { let first: String; let last: String }
    struct DOB: Decodable { let age: Int }
    struct Location: Decodable { let city: String; let country: String }
    struct Picture: Decodable { let large: URL?; let medium: URL? }
    struct Login: Decodable { let uuid: String }
    struct Registered: Decodable { let date: Date }

    let name: Name
    let dob: DOB
    let location: Location
    let email: String
    let phone: String
    let nat: String
    let picture: Picture
    let login: Login
    let registered: Registered

    func profile(page: Int) -> Profile {
        Profile(
            id: login.uuid,
            fullName: "\(name.first) \(name.last)",
            age: dob.age,
            city: location.city,
            country: location.country,
            email: email,
            phone: phone,
            nationality: nat,
            registeredDate: registered.date,
            photoURL: picture.large,
            thumbnailURL: picture.medium,
            page: page,
            decision: .pending
        )
    }
}

private extension JSONDecoder {
    static let randomUser: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
