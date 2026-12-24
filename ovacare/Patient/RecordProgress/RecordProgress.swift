import SwiftUI

struct DailyProgressEntryView: View {
    
    @StateObject private var viewModel = DailyProgressViewModel()
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    @State private var date: Date = Date()
    @State private var showDatePicker = false
    
    @State private var steps: String = ""
    @State private var calories: String = ""
    @State private var sleepHours: String = ""
    @State private var exerciseMinutes: String = ""
    @Binding var path:NavigationPath
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.4)
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(14)
            }

            if let msg = viewModel.successMessage {
                toastView(text: msg, color: .green)
            }

            if let err = viewModel.errorMessage {
                toastView(text: err, color: .red)
            }

            
            VStack(spacing: 24) {
                
                // Top gradient header
                topGradientHeader
                
                // Title
                Text("Daily  Progress  Entry")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.top, 4)
                
                // Form fields
                VStack(spacing: 14) {
                    dateField
                    textField(placeholder: "Steps",
                              text: $steps,
                              keyboard: .numberPad)
                    textField(placeholder: "Calories",
                              text: $calories,
                              keyboard: .numberPad)
                    textField(placeholder: "Sleep Hours",
                              text: $sleepHours,
                              keyboard: .decimalPad)
                    textField(placeholder: "Exercise Minutes",
                              text: $exerciseMinutes,
                              keyboard: .numberPad)
                }
                .padding(.horizontal, 24)
                
                // Save button
                Button {
                    viewModel.saveProgress(
                        date: date,
                        steps: steps,
                        calories: calories,
                        sleepHours: sleepHours,
                        exerciseMinutes: exerciseMinutes
                    )
                } label: {

                    Text("Save Progress")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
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
                .padding(.horizontal, 40)
                .padding(.top, 15)
                
                Spacer()
                
                // Bottom indicator
                Capsule()
                    .fill(Color.black.opacity(0.7))
                    .frame(width: 60, height: 4)
                    .padding(.bottom, 10)
            }
        }
        .sheet(isPresented: $showDatePicker) {
            VStack {
                DatePicker(
                    "Select Date",
                    selection: $date,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()
                
                Button("Done") {
                    showDatePicker = false
                }
                .padding(.bottom, 10)
            }
            .onChange(of: viewModel.isSaved) { val in
                if val {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        dismiss()
                    }
                }
            }

        }
        .navigationBarBackButtonHidden(false)
    }
    private func toastView(text: String, color: Color) -> some View {
        VStack {
            Spacer()
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(color.opacity(0.9))
                .foregroundColor(.white)
                .cornerRadius(14)
                .padding(.bottom, 30)
        }
    }

    
    // MARK: - Top Gradient with Back
    private var topGradientHeader: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.75, green: 0.47, blue: 1.0),
                    Color(red: 0.95, green: 0.92, blue: 1.0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
            .ignoresSafeArea(edges: .top)
            
            
        }
    }
    
    // MARK: - Date Field
    private var dateField: some View {
        Button {
            showDatePicker = true
        } label: {
            HStack {
                Text(dateText)
                    .foregroundColor(datePlaceholderShown ? .gray : .black)
                Spacer()
                Image(systemName: "calendar")
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.25), lineWidth: 1)
            )
        }
    }
    
    private var datePlaceholderShown: Bool {
        // if you want real logic: store a separate Bool; for now we always show formatted date
        false
    }
    
    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short   // mm/dd/yy style
        return formatter.string(from: date)
    }
    
    // MARK: - Text Field Helper
    private func textField(placeholder: String,
                           text: Binding<String>,
                           keyboard: UIKeyboardType = .default) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.25), lineWidth: 1)
            )
    }
}

//// MARK: - Preview
//struct DailyProgressEntryView_Previews: PreviewProvider {
//    static var previews: some View {
//        NavigationStack {
//            DailyProgressEntryView()
//        }
//    }
//}
