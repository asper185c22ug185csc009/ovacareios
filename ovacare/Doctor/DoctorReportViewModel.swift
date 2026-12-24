import Foundation

class DoctorReportsViewModel: ObservableObject {

    @Published var reports: [PatientReport] = []
    @Published var isLoading = false

    func fetchReports(patientId: Int, doctorId: Int) {
        
        print(" Sending patientId:", patientId)
           print(" Sending doctorId:", doctorId)


        guard let url = URL(string: ServiceApi.getPatientReports) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "doctor_id=\(doctorId)&patient_id=\(patientId)"
        request.httpBody = body.data(using: .utf8)

        isLoading = true

        URLSession.shared.dataTask(with: request) { data, _, error in

            if let error = error {
                print("❌ API Error:", error.localizedDescription)
                return
            }

            guard let data = data else { return }

            do {
                let result = try JSONDecoder().decode(PatientReportResponse.self, from: data)

                DispatchQueue.main.async {
                    self.isLoading = false
                    if result.success {
                        self.reports = result.data
                    }
                }

            } catch {
                print("❌ Decode Error:", error)
            }

        }.resume()
    }
}

struct PatientReportResponse: Decodable {
    let success: Bool
    let data: [PatientReport]
}

struct PatientReport: Identifiable, Decodable {
    let id: Int
    let file_name: String
    let file_url: String
    let upload_date: String
}
