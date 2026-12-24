//
//  LoginViewModel.swift
//  ovacare
//
//  Created by SAIL01 on 26/12/25.
//

import Foundation
import Combine


class LoginViewModel: ObservableObject {

    @Published var email = ""
    @Published var password = ""

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isLoggedIn = false
    @Published var userData: User?
    
    
    @Published  var selectedRole: UserRole = .patient

    private var cancellables = Set<AnyCancellable>()

    func login(completion: @escaping (_ success: Bool, _ message: String) -> Void) {

        guard !email.isEmpty, !password.isEmpty else {
            let msg = "Email and password required"
            errorMessage = msg
            completion(false, msg)
            return
        }

        isLoading = true
        errorMessage = nil

        APIClient.shared.postFormData(
            urlString: ServiceApi.Login, // Api
            parameters: [
                "email": email,
                "password": password,
                "role":selectedRole.rawValue
            ] // Formdata
        )
        .sink { completionResult in
            DispatchQueue.main.async {
                self.isLoading = false
            }

            if case let .failure(error) = completionResult { // Error Receive
                let msg = error.localizedDescription
                self.errorMessage = msg
                completion(false, msg)
            }
        } receiveValue: { (response: LoginResponse) in  // Data Receive
            if response.success == true {
                UserDefaults.standard.set(response.user.id, forKey: "USER_ID")
                UserDefaults.standard.set(response.user.role, forKey: "USER_ROLE")
                UserDefaults.standard.set(response.user.fullName, forKey: "USER_NAME")
                UserDefaults.standard.synchronize()
                    print(" LOGIN SAVED USER_ID =", response.user.id)
                print("USER_ROLE =", UserDefaults.standard.string(forKey: "USER_ROLE") ?? "nil")
                print(" DOCTOR USER_ID =", UserDefaults.standard.integer(forKey: "USER_ID"))


                    completion(true, response.message)// ✅ SUCCESS + MESSAGE
            } else {
                self.errorMessage = response.message
                completion(false, response.message)  // ✅ FAILURE + MESSAGE
            }
        }
        .store(in: &cancellables)
    }

}


struct LoginResponse: Decodable {
   
        let success: Bool
        let message: String
        let user: User
    }

  
    struct User: Codable {
        let id: Int
        let role, fullName, email, phone: String

        enum CodingKeys: String, CodingKey {
            case id, role
            case fullName = "full_name"
            case email, phone
        }
    }


