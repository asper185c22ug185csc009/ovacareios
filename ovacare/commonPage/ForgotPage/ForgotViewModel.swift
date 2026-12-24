import Foundation
import Combine

class ForgotViewModel: ObservableObject {

    @Published var email = ""
    @Published var newPassword = ""
    @Published var confirmPassword = ""

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false

    private var cancellables = Set<AnyCancellable>()

    func ForgotPassword(completion: @escaping (_ success: Bool, _ message: String) -> Void) {

        guard !email.isEmpty, !newPassword.isEmpty, !confirmPassword.isEmpty else {
            completion(false, "Email and new password required")
            return
        }
        guard newPassword == confirmPassword else {
            completion(false, "Not matched")
            return
        }

        isLoading = true
        errorMessage = nil

        APIClient.shared.postFormData(
            urlString: ServiceApi.ForgotPassword,
            parameters: [
                "email": email,
                "password": newPassword,
                
            ]
        )
        .sink { completionResult in
            DispatchQueue.main.async { self.isLoading = false }

            if case let .failure(error) = completionResult {
                completion(false, error.localizedDescription)
            }
        } receiveValue: { (response: ForgotPasswordResponse) in
            if response.success {
                completion(true, response.message)
            } else {
                completion(false, response.message)
            }
        }
        .store(in: &cancellables)
    }
}

struct ForgotPasswordResponse: Codable {
    let success: Bool
    let message: String
}
