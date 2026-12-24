import Foundation
import Combine

final class DoctorProgressViewModel: ObservableObject {

    @Published var stats: PatientStats?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func fetchProgress(patientId: Int) {

        let doctorId = UserDefaults.standard.integer(forKey: "USER_ID")
        if doctorId == 0 {
            errorMessage = "Doctor not logged in"
            return
        }

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.getPatientProgress,
            parameters: [
                "doctor_id": "\(doctorId)",
                "patient_id": "\(patientId)"
            ]
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: DoctorProgressResponse) in
            if response.success {
                self.stats = response.stats
            } else {
                self.errorMessage = "Failed to fetch patient progress"
            }
        }
        .store(in: &cancellables)
    }
}
struct DoctorProgressResponse: Decodable {
    let success: Bool
    let stats: PatientStats
}

struct PatientStats: Decodable {

    let steps: Int
    let calories: Int
    let exercise_minutes: Int

    let sleep_hours: String
    let weight: String
    let height: String
}
