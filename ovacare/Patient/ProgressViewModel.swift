import Foundation
import Combine

class ProgressViewModel: ObservableObject {

    @Published var steps: String = "0"
    @Published var calories: String = "0"
    @Published var sleep: String = "0 hrs"
    @Published var weightPoints: [WeightPoint] = []

    private var cancellables = Set<AnyCancellable>()

    func fetchProgress() {

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        print(" Fetch Progress for USER_ID =", userId)

        APIClient.shared.postFormData(
            urlString: ServiceApi.getProgress,
            parameters: ["user_id": "\(userId)"]
        )
        .sink { completion in
            if case let .failure(error) = completion {
                print("❌ Progress API Error:", error.localizedDescription)
            }
        } receiveValue: { (response: ProgressResponse) in
            print("✅ Progress Response:", response)

            DispatchQueue.main.async {
                self.steps = "\(response.stats.steps)"
                self.calories = "\(response.stats.calories)"
                self.sleep = "\(response.stats.sleep_hours) hrs"
                self.weightPoints = response.weight_progress
            }
        }
        .store(in: &cancellables)
    }
}

struct ProgressResponse: Decodable {
    let status: Bool
    let stats: Stats
    let weight_progress: [WeightPoint]
}

struct Stats: Decodable {
    let steps: Int
    let calories: Int
    let sleep_hours: String   // ⬅ MUST be String
}

struct WeightPoint: Identifiable, Decodable {
    let id = UUID()
    let month: String
    let value: Double
}

