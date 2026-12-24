import SwiftUI

enum CycleDayType: String {
    case regular, period, ovulation
}

struct MenstrualCalendarView: View {

    @State private var displayedMonth = Date()
    @State private var selectedDays: [Int: CycleDayType] = [:]
    @StateObject private var submitVM = SubmitCalendarViewModel()
    @State private var userName = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                headerCard

                calendarCard

                legendCard

                Button("Save") {
                    submitVM.submit(selectedDays: selectedDays, month: displayedMonth)
                }

                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .foregroundColor(.white)
                .cornerRadius(16)
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 16)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.94, blue: 1.0),
                    Color.white
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onAppear {
            self.userName = UserDefaults.standard.string(forKey: "USER_NAME") ?? ""
        }
    }

    // MARK: Header

    private var headerCard: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [
                    Color(red: 0.63, green: 0.33, blue: 0.99),
                    Color(red: 0.79, green: 0.49, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome \(userName) 👋")
                    .font(.title3.bold())
                    .foregroundColor(.white)

                Text("Track your menstrual & ovulation days easily")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(22)
        }
        .frame(height: 110)
        .cornerRadius(22)
        .padding(.horizontal, 20)
    }

    // MARK: Calendar Card

    private var calendarCard: some View {
        VStack(spacing: 16) {

            HStack {
                Button { changeMonth(-1) } label: {
                    Image(systemName: "chevron.left").foregroundColor(.purple)
                }
                Spacer()
                Text(monthYear)
                    .font(.headline)
                Spacer()
                Button { changeMonth(1) } label: {
                    Image(systemName: "chevron.right").foregroundColor(.purple)
                }
            }

            let weekdays = ["S","M","T","W","T","F","S"]
            HStack {
                ForEach(weekdays.indices, id: \.self) { i in
                    Text(weekdays[i])
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.gray)
                }
            }

            let days = generateDays()

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(days) { day in
                    dayCell(day)
                }
            }
            .overlay(
                VStack {
                    if let msg = submitVM.successMessage {
                        toastView(text: msg, color: .green)
                    }
                    if let err = submitVM.errorMessage {
                        toastView(text: err, color: .red)
                    }
                    Spacer()
                }
                .padding(.top, 40)
            )

        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))
        .padding(.horizontal, 20)
    }

    // MARK: Day Cell

    private func dayCell(_ day: CalendarDay) -> some View {
        Group {
            if let number = day.number {
                let type = selectedDays[number] ?? .regular

                ZStack {
                    Circle()
                        .fill(color(for: type))
                        .frame(width: 34, height: 34)

                    Text("\(number)")
                        .foregroundColor(type == .regular ? .black : .white)
                }
                .onTapGesture {
                    selectedDays[number] = nextType(type)
                }
            } else {
                Color.clear.frame(height: 34)
            }
        }
        .frame(height: 34)
    }

    private func nextType(_ type: CycleDayType) -> CycleDayType {
        switch type {
        case .regular: return .period
        case .period: return .ovulation
        case .ovulation: return .regular
        }
    }

    private func color(for type: CycleDayType) -> Color {
        switch type {
        case .regular: return .clear
        case .period: return .purple
        case .ovulation: return .purple.opacity(0.5)
        }
    }

    // MARK: Helpers

    private var monthYear: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }

    private func changeMonth(_ value: Int) {
        displayedMonth = Calendar.current.date(byAdding: .month, value: value, to: displayedMonth)!
    }

    struct CalendarDay: Identifiable {
        let id: Int
        let number: Int?
    }

    private func generateDays() -> [CalendarDay] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: displayedMonth)!
        let first = calendar.date(from: calendar.dateComponents([.year,.month], from: displayedMonth))!
        let weekday = calendar.component(.weekday, from: first)

        var result: [CalendarDay] = []
        var id = 0

        for _ in 0..<(weekday - 1) {
            result.append(CalendarDay(id: id, number: nil))
            id += 1
        }

        for d in range {
            result.append(CalendarDay(id: id, number: d))
            id += 1
        }

        return result
    }

    // MARK: Legend

    private var legendCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Legend").font(.headline)
            legendRow(color: .purple, text: "Period Days")
            legendRow(color: .purple.opacity(0.5), text: "Ovulation Window")
            legendRow(color: .gray.opacity(0.4), text: "Regular Days")
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))
        .padding(.horizontal, 20)
    }

    private func legendRow(color: Color, text: String) -> some View {
        HStack {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(text)
            Spacer()
        }
    }
    private func toastView(text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(20)
            .shadow(radius: 4)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        submitVM.successMessage = nil
                        submitVM.errorMessage = nil
                    }
                }
            }
    }

        
}

