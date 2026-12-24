import Foundation
import Combine

final class UploadReportViewModel: ObservableObject {
    
    @Published var isUploading = false
    @Published var successMessage: String?
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    func uploadReport(fileURL: URL) {
        
        if isUploading { return }
        isUploading = true
        
        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        if userId == 0 {
            self.errorMessage = "User not logged in"
            self.isUploading = false
            return
        }
        
        APIClient.shared.uploadReport(
            urlString: ServiceApi.UploadReport,
            fileURL: fileURL,
            parameters: [
                "user_id": "\(userId)"
            ]
        )
        .sink { completion in
            self.isUploading = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: UploadReportResponse) in
            if response.success {
                self.successMessage = response.message
            } else {
                self.errorMessage = response.message
            }
        }
        .store(in: &cancellables)
    }
    struct UploadReportResponse: Decodable {
        let success: Bool
        let message: String
    }
}
