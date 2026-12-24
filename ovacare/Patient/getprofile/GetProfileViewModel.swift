import Foundation
import Combine

final class ProfileViewModel: ObservableObject {

    @Published var fullName = ""
    @Published var email = ""
    @Published var phone = ""
    @Published var age = ""
    @Published var patientSince = ""
    @Published var profileImageURL: String?

    private var cancellables = Set<AnyCancellable>()

    func fetchProfile() {

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        if userId == 0 { return }

        let params = ["user_id": "\(userId)"]

        APIClient.shared.postURLEncoded(
            urlString: ServiceApi.FetchProfile,
            parameters: ["user_id": "\(userId)"]
        )

        .sink { completion in
            if case let .failure(error) = completion {
                print("Fetch error:", error.localizedDescription)
            }
        } receiveValue: { (response: FetchProfileResponse) in
            if response.success {
                let user = response.data.user
                self.fullName = user.full_name ?? ""
                self.email = user.email ?? ""
                self.phone = user.phone ?? ""
                self.profileImageURL = user.profile_url

                if let patient = response.data.patient_details {
                    self.age = "\(patient.age)"
                    self.patientSince = patient.patient_since
                }
            }
        }
        .store(in: &cancellables)
    }
}

// MARK: - Response Models

struct FetchProfileResponse: Decodable {
    let success: Bool
    let data: ProfileData
}

struct ProfileData: Decodable {
    let user: ProfileUser
    let patient_details: PatientDetails?
}

struct ProfileUser: Decodable {
    let full_name: String?
    let email: String?
    let phone: String?
    let profile_url: String?
}

struct PatientDetails: Decodable {
    let age: Int
    let patient_since: String
}

