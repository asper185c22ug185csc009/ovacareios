import Foundation
import Combine

final class FixAppointmentViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var successMessage: String?
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func bookAppointment(
        patientId: Int,
        doctorId: Int,
        selectedDate: Date,
        selectedTime: String,
        notes: String
    ) {

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let dateString = formatter.string(from: selectedDate)

        let params: [String: String] = [
            "patient_id": "\(patientId)",
            "doctor_id": "\(doctorId)",
            "appointment_date": dateString,
            "appointment_time": selectedTime,
            "notes": notes
        ]

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.BookAppointment,   // <-- your API path
            parameters: params
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: FixAppointmentResponse) in
            if response.status {
                self.successMessage = response.message
            } else {
                self.errorMessage = response.message
            }
        }
        .store(in: &cancellables)
    }
}

struct FixAppointmentResponse: Decodable {
    let status: Bool
    let message: String
}
