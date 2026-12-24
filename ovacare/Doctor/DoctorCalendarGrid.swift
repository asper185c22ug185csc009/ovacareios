import SwiftUI

struct DoctorCalendarGrid: View {

    let days: [Int: CycleDayType]
    let month: Date

    var body: some View {

        let range = Calendar.current.range(of: .day, in: .month, for: month) ?? 1..<32

        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
            ForEach(range, id: \.self) { day in
                ZStack {
                    Circle()
                        .fill(color(for: days[day]))
                        .frame(width: 34, height: 34)

                    Text("\(day)")
                        .foregroundColor(days[day] == nil ? .black : .white)
                }
            }
        }
    }

    private func color(for type: CycleDayType?) -> Color {
        switch type {
        case .period: return .purple
        case .ovulation: return .purple.opacity(0.5)
        default: return .clear
        }
    }
}
