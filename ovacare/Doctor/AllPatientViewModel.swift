import Foundation
import Combine

class AllPatientsViewModel: ObservableObject {

    @Published var patients: [Patient] = []
    @Published var isLoading = false

    private var cancellables = Set<AnyCancellable>()

    func fetchAllPatients() {

        guard let url = URL(string: ServiceApi.getAllPatients) else { return }

        isLoading = true

        URLSession.shared.dataTask(with: url) { data, _, error in

            if let error = error {
                print("❌ API Error:", error.localizedDescription)
                return
            }

            guard let data = data else { return }

            do {
                let response = try JSONDecoder().decode(AllPatientsResponse.self, from: data)

                DispatchQueue.main.async {
                    self.isLoading = false
                    if response.status {
                        self.patients = response.patients.map { dto in
                            Patient(
                                id: dto.id,
                                initials: String(dto.name.prefix(1)),
                                name: dto.name,
                                profileImage: dto.profile_image,
                                status: dto.status,
                                lastUpdated: dto.last_updated,
                                statusColor: dto.status == "Vital" ? .red :
                                             dto.status == "Moderate" ? .orange : .teal
                            )
                        }
                    }
                }

            } catch {
                print("❌ Decode Error:", error)
            }

        }.resume()
    }

}

struct AllPatientsResponse: Decodable {
    let status: Bool
    let patients: [PatientDTO]
}

struct PatientDTO: Identifiable, Decodable {
    let id: Int
    let name: String
    let profile_image: String?
    let status: String
    let last_updated: String
}


