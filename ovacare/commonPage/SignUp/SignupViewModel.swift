//
//  SignupViewModel.swift
//  ovacare
//
//  Created by SAIL01 on 26/12/25.
//



import Foundation
import Combine


class SignupViewModel: ObservableObject {

    @Published var email = ""
    @Published var password = ""
    
    
    @Published  var fullName: String = ""

   
    @Published  var confirmPassword: String = ""
    
    @Published  var phone: String = ""

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isLoggedIn = false
    
    @Published  var selectedRole: UserRole = .patient   // using existing enum
   
    
    
   

    private var cancellables = Set<AnyCancellable>()

    func signup(completion: @escaping (_ success: Bool, _ message: String) -> Void) {

        guard !email.isEmpty, !password.isEmpty , !phone.isEmpty, !fullName.isEmpty, !confirmPassword.isEmpty else {
            let msg = "fill required fields"
            errorMessage = msg
            completion(false, msg)
            return
        }

        isLoading = true
        errorMessage = nil

        APIClient.shared.postFormData(
            urlString: ServiceApi.Signup, // Api
            parameters: [
                "email": email,
                "phone": phone,
                "password": password,
                "role":selectedRole.rawValue,
                "full_name":fullName,
                "confirm_password":password
                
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
        } receiveValue: { (response: SignUpResponse) in  // Data Receive
            if response.success == true {
                self.errorMessage = response.message
                completion(true, response.message)   // ✅ SUCCESS + MESSAGE
            } else {
                self.errorMessage = response.message
                completion(false, response.message)  // ✅ FAILURE + MESSAGE
            }
        }
        .store(in: &cancellables)
    }

}


struct SignUpResponse: Decodable {
   
        let success: Bool
        let message: String
  
    }


