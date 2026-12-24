import SwiftUI

struct MovementProgressView: View {
    @Binding var path:NavigationPath
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ProgressViewModel()

    // Sample weight data
//    struct WeightPoint: Identifiable {
//        let id = UUID()
//        let month: String
//        let value: Double
//    }
//    
//    private let weightData: [WeightPoint] = [
//        .init(month: "Jan", value: 70),
//        .init(month: "Feb", value: 68),
//        .init(month: "Mar", value: 66),
//        .init(month: "Apr", value: 64),
//        .init(month: "May", value: 61)
//    ]
//    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.94, green: 0.90, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    
                    header
                    
                    statCardsRow
                        .padding(.horizontal, 16)
                    
                    weightChartCard
                        .padding(.horizontal, 16)
                    
                    recordButton
                        .padding(.horizontal, 24)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .onAppear {
            viewModel.fetchProgress()
        }

        .navigationBarBackButtonHidden(true)
    }
    
    
    // MARK: - Header
    private var header: some View {
        VStack(spacing: 40) {
            
            
            Text("Track Movement")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.top, 45)
    }
    
    
    // MARK: - Stat Cards Row
    private var statCardsRow: some View {
        HStack(spacing: 12) {
            StatCardView(iconName: "figure.walk", title: "Steps", value: viewModel.steps)
            StatCardView(iconName: "flame.fill", title: "Calories", value: viewModel.calories)
            StatCardView(iconName: "moon.fill", title: "Sleep", value: viewModel.sleep)
        }
    }

    
    // MARK: - Weight Chart Card
    private var weightChartCard: some View {

        let weightData = viewModel.weightPoints
        let values = weightData.map { $0.value }
        let maxValue = values.max() ?? 1
        let minValue = values.min() ?? 0
        let range = max(maxValue - minValue, 1)

        return VStack(alignment: .leading, spacing: 12) {

            Text("Weight Progress")
                .font(.system(size: 15, weight: .semibold))

            GeometryReader { geo in
                let width = geo.size.width
                let height = geo.size.height
                let safeCount = max(weightData.count - 1, 1)

                ZStack {

                    // Grid
                    VStack {
                        ForEach(0..<4, id: \.self) { _ in
                            Rectangle().fill(Color.gray.opacity(0.2)).frame(height: 1)
                            Spacer()
                        }
                        Rectangle().fill(Color.gray.opacity(0.2)).frame(height: 1)
                    }

                    // Line Path
                    Path { path in
                        for i in weightData.indices {
                            let point = weightData[i]
                            let x = width * CGFloat(i) / CGFloat(safeCount)
                            let y = height * (1 - CGFloat((point.value - minValue) / range))

                            if i == weightData.startIndex {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(Color.purple, lineWidth: 2)

                    // Points
                    ForEach(Array(weightData.enumerated()), id: \.1.id) { i, point in
                        let x = width * CGFloat(i) / CGFloat(safeCount)
                        let y = height * (1 - CGFloat((point.value - minValue) / range))

                        Circle()
                            .fill(Color.purple)
                            .frame(width: 8, height: 8)
                            .position(x: x, y: y)
                    }
                }
            }
            .frame(height: 160)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))
        .shadow(radius: 4)
    }

    
    
    // MARK: - Record Button
    private var recordButton: some View {
        Button(action: {
            path.append(AppRoute.saveprogress)//open record daily progress screen
        }) {
            Text("Record Daily Progress")
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.63, green: 0.33, blue: 0.99),
                                    Color(red: 0.79, green: 0.49, blue: 1.0)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .foregroundColor(.white)
        }
    }
}

//struct MovementProgressView_Previews: PreviewProvider {
//    static var previews: some View {
//        NavigationStack {
//            MovementProgressView()
//        }
//    }
//}


// MARK: - Reusable Stat Card
private struct StatCardView: View {
    let iconName: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.purple)
            }
            
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.03),
                radius: 6, x: 0, y: 3)
    }
}
