import Foundation
import Combine

final class PatientNotificationsViewModel: ObservableObject {

    @Published var notifications: [PatientNotificationItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func fetchNotifications() {

        let patientId = UserDefaults.standard.integer(forKey: "USER_ID")
        if patientId == 0 {
            errorMessage = "User not logged in"
            return
        }

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.GetNotifications,
            parameters: ["user_id": "\(patientId)"]
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: PatientNotificationsResponse) in
            if response.status {
                self.notifications = response.notifications
            }
        }
        .store(in: &cancellables)
    }
    
    func markAsRead(id: Int) {

        // 🔹 Remove locally first (instant UI update)
        notifications.removeAll { $0.id == id }

        APIClient.shared.postFormData(
            urlString: ServiceApi.MarkNotificationRead,
            parameters: ["notification_id": "\(id)"]
        )
        .sink { _ in } receiveValue: { (_: SimpleResponse) in }
        .store(in: &cancellables)
    }

}
struct PatientNotificationItem: Identifiable, Decodable {
    let id: Int
    let sender_id: Int
    let sender_name: String
    let message: String
    let created_at: String
}
struct PatientNotificationsResponse: Decodable {
    let status: Bool
    let notifications: [PatientNotificationItem]
}

