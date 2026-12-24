// Simple ObservableObject to hold the current logged in user

import Foundation
import Combine

final class UserSession: ObservableObject {
    @Published var currentUser: AppUser?

    static let shared = UserSession()

    private init() {}
}
