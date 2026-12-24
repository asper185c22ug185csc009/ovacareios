import SwiftUI

enum PCOSCategory: String, CaseIterable {
    case mild = "Mild"
    case moderate = "Moderate"
    case severe = "Severe"
}

struct PCOSCategoryResultView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Selected category comes from previous screen
    @State private var selectedCategory: PCOSCategory
    
    // Custom init so we can pass a category
    init(category: PCOSCategory) {
        _selectedCategory = State(initialValue: category)
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 80) {
                
                // Top bar with light lavender background
                ZStack(alignment: .leading) {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.90, green: 0.82, blue: 1.0),
                            Color.white
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 110)
                    .ignoresSafeArea(edges: .top)
                    
//                    HStack {
//                        Button(action: { dismiss() }) {
//                            Image(systemName: "chevron.left")
//                                .font(.system(size: 16, weight: .semibold))
//                                .foregroundColor(Color.purple)
//                        }
//                        .padding(.leading, 16)
//                        
//                        Spacer()
//                    }
                }
                
                // Title
                Text("Your PCOS Category")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.top, 16)
                
                // Category buttons
                VStack(spacing: 30) {
                    categoryButton(for: .mild)
                    categoryButton(for: .moderate)
                    categoryButton(for: .severe)
                }
                .padding(.horizontal, 24)
                
                // Description card
                VStack {
                    Text(descriptionText(for: selectedCategory))
                        .font(.system(size: 14))
                        .foregroundColor(.black.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(18)
                }
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05),
                                radius: 6, x: 0, y: 3)
                )
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Category Button View
    private func categoryButton(for category: PCOSCategory) -> some View {
        let isSelected = selectedCategory == category

        return Text(category.rawValue)
            .font(.system(size: 20, weight: isSelected ? .bold : .regular))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? backgroundColor(for: category) : Color.gray.opacity(0.15))
            .foregroundColor(isSelected ? foregroundColor(for: category) : .gray)
            .cornerRadius(20)
            .opacity(isSelected ? 1 : 0.4)
    }

    
    // MARK: - Styling Helpers
    private func backgroundColor(for category: PCOSCategory) -> Color {
        switch category {
        case .mild:
            return Color(red: 0.95, green: 0.95, blue: 0.97)              // light grey
        case .moderate:
            return Color(red: 0.82, green: 0.73, blue: 1.0)               // lavender
        case .severe:
            return Color(red: 0.42, green: 0.16, blue: 0.81)              // deep purple
        }
    }
    
    private func foregroundColor(for category: PCOSCategory) -> Color {
        switch category {
        case .mild:
            return .black
        case .moderate, .severe:
            return .white
        }
    }
    
    private func descriptionText(for category: PCOSCategory) -> String {
        switch category {
        case .mild:
            return "Based on your responses, you have mild PCOS symptoms."
        case .moderate:
            return "Based on your responses, you have moderate PCOS symptoms."
        case .severe:
            return "Based on your responses, you have severe PCOS symptoms."
        }
    }
}

struct PCOSCategoryResultView_Previews: PreviewProvider {
    static var previews: some View {
        PCOSCategoryResultView(category: .moderate)
    }
}
