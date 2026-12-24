// AppUser model used across the app

import Foundation

struct AppUser: Codable, Identifiable {
    let id: Int
    let role: String
    let fullName: String
    let email: String
    let phone: String

    enum CodingKeys: String, CodingKey {
        case id, role
        case fullName = "full_name"
        case email, phone
    }

    var displayName: String {
        fullName
    }
}
