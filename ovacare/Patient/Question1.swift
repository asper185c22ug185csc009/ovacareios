import SwiftUI

struct Question: Identifiable {
    let id = UUID()
    let text: String
    let options: [String]
}

struct OptionButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        let backgroundColor: Color = {
            if configuration.isPressed {
                return Color.purple.opacity(0.25)
            } else if isSelected {
                return Color.purple.opacity(0.18)
            } else {
                return Color.white
            }
        }()

        let borderColor: Color = isSelected ? Color.purple : Color.clear

        return configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05),
                    radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.18), value: configuration.isPressed)
            .animation(.easeInOut(duration: 0.18), value: isSelected)
    }
}

struct BaseQuestionView: View {

    let totalQuestions: Int
    let questionText: String

    @State private var selectedOption: String? = nil
    @State private var questionNumber: Int = 0
    @State private var showSubmit: Bool = false

    @State private var showResult: Bool = false
    @State private var resultCategory: PCOSCategory = .moderate
    @State private var answers: [String] = []

    let questions: [Question] = [
        Question(text: "Do you experience irregular menstrual cycles?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Have you noticed excessive hair growth?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you often experience acne or oily skin?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you have difficulty losing weight?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you experience hair thinning or hair fall?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you frequently feel tired or fatigued?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you notice mood swings or irritability?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you experience cravings for sugary foods?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you have difficulty sleeping?", options: ["Yes", "No", "Sometimes"]),
        Question(text: "Do you experience abdominal bloating?", options: ["Yes", "No", "Sometimes"])
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.86, green: 0.76, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {

                VStack(alignment: .leading, spacing: 6) {
                    Text("PCOS Assessment")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)

                    Text("Question \(questionNumber + 1) of \(totalQuestions)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)

                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.73, green: 0.51, blue: 1.0),
                                Color(red: 0.88, green: 0.70, blue: 1.0)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing))
                )
                .padding(.horizontal, 25)
                .padding(.top, 12)

                Text(questions[questionNumber].text)
                    .font(.system(size: 20, weight: .semibold))
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 12) {
                    ForEach(questions[questionNumber].options, id: \.self) { option in
                        Button {
                            selectedOption = option
                            answers.append(option)

                            let currentIndex = questionNumber
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                guard currentIndex == questionNumber else { return }
                                if questionNumber < questions.count - 1 {
                                    questionNumber += 1
                                    selectedOption = nil
                                } else {
                                    showSubmit = true
                                }
                            }
                        } label: {
                            HStack {
                                Text(option)
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        .buttonStyle(OptionButtonStyle(isSelected: selectedOption == option))
                    }
                }
                .padding(.horizontal, 16)

                Spacer()

                if showSubmit {
                    Button {
                        resultCategory = calculateCategory()
                        showResult = true
                    } label: {
                        Text("Submit")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .cornerRadius(14)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationDestination(isPresented: $showResult) {
            PCOSCategoryResultView(category: resultCategory)
        }
    }

    private func calculateCategory() -> PCOSCategory {
        let yesCount = answers.filter { $0 == "Yes" }.count
        let sometimesCount = answers.filter { $0 == "Sometimes" }.count

        if yesCount >= 8 {
            return .severe
        } else if yesCount >= 5 || sometimesCount >= 5 {
            return .moderate
        } else {
            return .mild
        }
    }
}
