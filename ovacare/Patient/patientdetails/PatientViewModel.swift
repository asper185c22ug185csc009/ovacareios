import Foundation
import Combine

class PatientDetailsViewModel: ObservableObject {


    @Published var isLoading = false
    @Published var message: String = ""
    @Published var isSuccess = false

    private var cancellables = Set<AnyCancellable>()

    func savePatientDetails(
        userId: Int,
        name: String,
        age: String,
        height: String,
        weight: String,
        hip: String,
        waist: String,
        maritalStatus: String,
        childrenCount: String,
        otherDiseases: String,
        completion: @escaping (Bool, String) -> Void
    ) {

        isLoading = true

        let params: [String:String] = [
            "user_id": "\(userId)",
            "name": name,
            "age": age,
            "height_cm": height,
            "weight_kg": weight,
            "hip_cm": hip,
            "waist_cm": waist,
            "marital_status": maritalStatus,
            "children_count": childrenCount,
            "other_diseases": otherDiseases
        ]

        APIClient.shared.postFormData(
            urlString: ServiceApi.savePatientDetails,
            parameters: params
        )
        .sink { completionResult in
            DispatchQueue.main.async { self.isLoading = false }

            if case let .failure(error) = completionResult {
                completion(false, error.localizedDescription)
            }
        } receiveValue: { (response: savePatientDetailsResponse) in
            completion(response.success, response.message)
        }
        .store(in: &cancellables)
    }
}


struct savePatientDetailsResponse: Decodable {
    let success: Bool
    let message: String
}
