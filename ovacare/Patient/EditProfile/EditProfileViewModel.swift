import Foundation
import Combine
import UIKit

final class EditProfileViewModel: ObservableObject {

    @Published var isSaving = false
    @Published var successMessage: String?
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func updateProfile(
        fullName: String,
        email: String,
        phone: String,
        age: String,
        height: String,
        weight: String,
        bloodType: String,
        profileImage: UIImage?
    ) {

        if isSaving { return }
        isSaving = true

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        if userId == 0 {
            self.errorMessage = "User not logged in"
            self.isSaving = false
            return
        }

        var params: [String: String] = [
            "user_id": "\(userId)",
            "full_name": fullName,
            "email": email,
            "phone": phone,
            "age": age,
            "height_cm": height,
            "weight_kg": weight,
            "blood_type": bloodType
        ]

        // remove empty fields
        params = params.filter { !$0.value.isEmpty }

        APIClient.shared.uploadProfile(

            urlString: ServiceApi.UpdateProfile,
            parameters: params,
            profileImage: profileImage
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isSaving = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: EditProfileResponse) in
            if response.success {
                self.successMessage = response.message
            } else {
                self.errorMessage = response.message
            }
        }
        .store(in: &cancellables)
    }
}

struct EditProfileResponse: Decodable {
    let success: Bool
    let message: String
}

