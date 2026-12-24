import Foundation
import Combine

final class SubmitCalendarViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var successMessage: String?
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func submit(selectedDays: [Int: CycleDayType], month: Date) {

        let userId = UserDefaults.standard.integer(forKey: "USER_ID")
        if userId == 0 {
            errorMessage = "User not logged in"
            return
        }

        let calendar = Calendar.current
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"

        let periodDays = selectedDays
            .filter { $0.value == .period }
            .map { $0.key }
            .sorted()

        let ovuDays = selectedDays
            .filter { $0.value == .ovulation }
            .map { $0.key }
            .sorted()

        guard let pStart = periodDays.first,
              let pEnd = periodDays.last else {
            errorMessage = "Please select your period days"
            return
        }

        var periodStartDate = calendar.date(bySetting: .day, value: pStart, of: month)!
        var periodEndDate   = calendar.date(bySetting: .day, value: pEnd, of: month)!

        // 🔥 FIX – ensure valid range
        if periodStartDate > periodEndDate {
            swap(&periodStartDate, &periodEndDate)
        }

        var ovuStartDate = ovuDays.first.flatMap { calendar.date(bySetting: .day, value: $0, of: month) }
        var ovuEndDate   = ovuDays.last.flatMap { calendar.date(bySetting: .day, value: $0, of: month) }

        if let s = ovuStartDate, let e = ovuEndDate, s > e {
            swap(&ovuStartDate!, &ovuEndDate!)
        }

        let params: [String:String] = [
            "user_id": "\(userId)",
            "period_start": f.string(from: periodStartDate),
            "period_end": f.string(from: periodEndDate),
            "ovulation_start": ovuStartDate != nil ? f.string(from: ovuStartDate!) : "",
            "ovulation_end": ovuEndDate != nil ? f.string(from: ovuEndDate!) : ""
        ]

        isLoading = true

        APIClient.shared.postFormData(
            urlString: ServiceApi.MenstrualCalendar,
            parameters: params
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            self.isLoading = false
            if case let .failure(err) = completion {
                self.errorMessage = err.localizedDescription
            }
        } receiveValue: { (response: SimpleResponse1) in
            if response.success {
                self.successMessage = response.message
            } else {
                self.errorMessage = response.message
            }
        }
        .store(in: &cancellables)
    }
}

struct SimpleResponse1: Decodable {
    let success: Bool
    let message: String
}
