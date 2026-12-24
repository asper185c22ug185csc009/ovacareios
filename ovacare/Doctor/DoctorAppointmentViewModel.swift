import Combine
import Foundation
import Combine


final class DoctorAppointmentsViewModel: ObservableObject {

    @Published var appointments: [DoctorAppointmentItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    var uiAppointments: [DoctorAppointmentUI] {
            appointments.map { DoctorAppointmentUI(db: $0) }
        }
    func fetchAppointments(status: String? = nil) {

        let doctorId = UserDefaults.standard.integer(forKey: "USER_ID")
        if doctorId == 0 {
            errorMessage = "Doctor not logged in"
            return
        }

        var params: [String:String] = ["doctor_id": "\(doctorId)"]
        if let status = status {
            params["status"] = status
        }

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.GetDoctorAppointments,
            parameters: params
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false
            if case let .failure(error) = completion {
                self.errorMessage = error.localizedDescription
            }
        } receiveValue: { (response: DoctorAppointmentsResponse) in
            if response.success {
                self.appointments = response.data
            } else {
                self.errorMessage = "Failed to fetch appointments"
            }
        }
        .store(in: &cancellables)
    }
    
    // Accept / Reject appointment and notify patient
    func updateStatus(appointmentId: Int, status: String) {

        let doctorId = UserDefaults.standard.integer(forKey: "USER_ID")
        if doctorId == 0 { return }

        APIClient.shared.postFormData(
            urlString: ServiceApi.UpdateAppointmentStatus,
            parameters: [
                "appointment_id": "\(appointmentId)",
                "doctor_id": "\(doctorId)",
                "status": status
            ]
        )
        .receive(on: DispatchQueue.main)
        .sink { _ in } receiveValue: { (_: SimpleResponse) in
            self.fetchAppointments(status: "pending")
        }
        .store(in: &cancellables)
    }


}




struct DoctorAppointmentItem: Identifiable, Decodable {
    let id: Int        // DB appointment id
    let patient_id: Int
    let patient_name: String
    let patient_email: String
    let appointment_date: String
    let appointment_time: String
    let status: String
    let notes: String?
    let created_at: String
}


struct DoctorAppointmentsResponse: Decodable {
    let success: Bool
    let data: [DoctorAppointmentItem]
}

