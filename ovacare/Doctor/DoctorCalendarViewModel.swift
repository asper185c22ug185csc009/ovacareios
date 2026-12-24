
import Foundation
import Combine

final class DoctorCalendarViewModel: ObservableObject {
    
    @Published var highlightedDays: [Int: CycleDayType] = [:]
    
    private var cancellables = Set<AnyCancellable>()
    
    func fetch(patientId: Int) {

        let params = ["user_id": "\(patientId)"]

        APIClient.shared.postFormData(
            urlString: ServiceApi.fetchCycleDates,
            parameters: params
        )
        .receive(on: DispatchQueue.main)
        .sink { _ in } receiveValue: { (res: FetchCycleResponse) in
            guard res.success, let data = res.data else { return }

            self.loadMonthFromServer(periodStart: data.period_start)
            self.mapDates(data: data)
        }
        .store(in: &cancellables)
    }
    @Published var displayedMonth = Date()

    private func loadMonthFromServer(periodStart: String) {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        if let d = f.date(from: periodStart) {
            displayedMonth = d
        }
    }


    
    private func mapDates(data: CycleDates) {

        var result: [Int: CycleDayType] = [:]
        let calendar = Calendar.current
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"

        func addRange(_ start: String, _ end: String, type: CycleDayType) {
            guard let s = f.date(from: start),
                  let e = f.date(from: end) else { return }

            var current = s
            while current <= e {
                let day = calendar.component(.day, from: current)
                result[day] = type
                current = calendar.date(byAdding: .day, value: 1, to: current)!
            }
        }

        addRange(data.period_start, data.period_end, type: .period)
        addRange(data.ovulation_start, data.ovulation_end, type: .ovulation)

        highlightedDays = result
    }

}
struct FetchCycleResponse: Decodable {
    let success: Bool
    let data: CycleDates?
}

struct CycleDates: Decodable {
    let period_start: String
    let period_end: String
    let ovulation_start: String
    let ovulation_end: String
}
