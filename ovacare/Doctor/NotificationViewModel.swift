import Foundation
import Combine

struct NotificationItem: Decodable, Identifiable {
    let id: Int
    let sender_id: Int
    let sender_name: String
    let type: String
    let reference_id: Int
    let message: String
    let is_read: Bool
    let created_at: String
}

struct NotificationsResponse: Decodable {
    let status: Bool
    let notifications: [NotificationItem]
}

import Foundation
import Combine

final class DoctorNotificationsViewModel: ObservableObject {

    @Published var notifications: [NotificationItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func fetchNotifications() {

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        if userId == 0 {
            errorMessage = "User not logged in"
            isLoading = false
            return
        }

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.GetNotifications,
            parameters: ["user_id": "\(userId)"]
        )
        .timeout(.seconds(10), scheduler: DispatchQueue.main)
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false

            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }

        } receiveValue: { (response: NotificationsResponse) in
            self.notifications = response.notifications
        }
        .store(in: &cancellables)
    }

    func markAsRead(id: Int) {

        APIClient.shared.postFormData(
            urlString: ServiceApi.MarkNotificationRead,
            parameters: ["notification_id": "\(id)"]
        )
        .sink { _ in } receiveValue: { (_: SimpleResponse) in }
        .store(in: &cancellables)
    }

}

struct SimpleResponse: Decodable {
    let status: Bool
}
