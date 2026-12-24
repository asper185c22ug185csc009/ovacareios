import Foundation
import Combine

final class DailyProgressViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var isSaved = false

    private var cancellables = Set<AnyCancellable>()

    func saveProgress(date: Date,
                      steps: String,
                      calories: String,
                      sleepHours: String,
                      exerciseMinutes: String) {

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        guard userId > 0 else {
            errorMessage = "User not logged in"
            return
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let params: [String: String] = [
            "user_id": "\(userId)",
            "entry_date": formatter.string(from: date),
            "steps": steps,
            "calories": calories,
            "sleep_hours": sleepHours,
            "exercise_minutes": exerciseMinutes
        ]

        isLoading = true
        errorMessage = nil
        isSaved = false

        APIClient.shared.postFormData(
            urlString: ServiceApi.RecordProgress,
            parameters: params
        )
        .sink { completion in
            DispatchQueue.main.async { self.isLoading = false }

            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }

        } receiveValue: { (response: RecordProgressResponse) in
            DispatchQueue.main.async {
                if response.success {
                    self.successMessage = response.message
                    self.isSaved = true
                } else {
                    self.errorMessage = response.message
                }
            }
        }
        .store(in: &cancellables)
    }
}



struct RecordProgressResponse: Decodable {
    let success: Bool
    let message: String
}
