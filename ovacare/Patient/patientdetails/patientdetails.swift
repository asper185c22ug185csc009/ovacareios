import SwiftUI

struct PatientDetailsView: View {
    
    @StateObject private var viewModel = PatientDetailsViewModel()
    @State private var showAlert = false
    @State private var alertMessage = ""

    @State private var name = ""
    @State private var age = ""
    @State private var height = ""
    @State private var weight = ""
    @State private var hip = ""
    @State private var waist = ""
    
    @State private var maritalStatus = ""
    @State private var childrenCount = "0"
    @State private var otherDiseases = ""
    
    @Binding var path: NavigationPath
    
    private var loggedInUserId: Int {
        let id = UserDefaults.standard.integer(forKey: "USER_ID")
        return id == 0 ? -1 : id
    }

    
    private let childrenOptions = ["0", "1", "2", "3", "4 or more"]
    
    // Computed summary (if you need to send to backend later)
    var obstetricScoreSummary: String {
        if maritalStatus == "Unmarried" {
            return "Unmarried"
        } else if maritalStatus == "Married" {
            return "Married - \(childrenCount) children"
        }
        return ""
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.93, green: 0.88, blue: 0.99),
                    Color(red: 0.86, green: 0.93, blue: 1.0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Decorative circles
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 220, height: 220)
                    .offset(x: -150, y: -260)
                
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 160, height: 160)
                    .offset(x: 140, y: -220)
                
                Circle()
                    .fill(Color.white.opacity(0.16))
                    .frame(width: 260, height: 260)
                    .offset(x: 180, y: 320)
            }
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // HEADER
                    VStack(spacing: 6) {
                        Text("Patient Details")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(Color(red: 0.25, green: 0.15, blue: 0.55))
                        
                        Text("Fill in the patient’s basic and clinical information")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 6)
                    
                    // MAIN CARD
                    VStack(spacing: 18) {
                        
                        // Section: Basic Info
                        sectionHeader(icon: "person.crop.circle", title: "Basic Information")
                        
                        VStack(spacing: 12) {
                            labeledField(icon: "person.fill", placeholder: "Name", text: $name)
                            
                            HStack(spacing: 12) {
                                labeledField(icon: "calendar", placeholder: "Age", text: $age)
                                labeledField(icon: "ruler", placeholder: "Height (cm)", text: $height)
                            }
                            
                            HStack(spacing: 12) {
                                labeledField(icon: "scalemass", placeholder: "Weight (kg)", text: $weight)
                                // BMI display (read-only)
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("BMI (Auto)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    HStack {
                                        Text(calculateBMI())
                                            .foregroundColor(.primary)
                                        Spacer()
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
                                    )
                                }
                            }
                        }
                        
                        // Section: Measurements
                        sectionHeader(icon: "figure.arms.open", title: "Body Measurements")
                        
                        HStack(spacing: 12) {
                            labeledField(icon: "arrow.left.and.right", placeholder: "Hip (cm)", text: $hip)
                            labeledField(icon: "arrow.left.and.right.circle", placeholder: "Waist (cm)", text: $waist)
                        }
                        
                        // Section: Obstetric Score
                        sectionHeader(icon: "heart.circle.fill", title: "Obstetric Score")
                        
                        obstetricScoreUI
                        
                        // Section: Other Diseases
                        sectionHeader(icon: "cross.case.fill", title: "Other Conditions")
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Other Diseases")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("eg. Thyroid, Diabetes, Hypertension…", text: $otherDiseases, axis: .vertical)
                                .lineLimit(2...4)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
                                )
                        }
                        
                        // NEXT BUTTON
                        Button(action: {
                            
                            if loggedInUserId == -1 {
                                    alertMessage = "User not logged in"
                                    showAlert = true
                                    return
                                }
                            viewModel.savePatientDetails(
                                    userId: loggedInUserId,   // replace with logged-in 
                                    name: name,
                                    age: age,
                                    height: height,
                                    weight: weight,
                                    hip: hip,
                                    waist: waist,
                                    maritalStatus: maritalStatus,
                                    childrenCount: childrenCount,
                                    otherDiseases: otherDiseases
                                ) { success, message in
                                    alertMessage = message
                                    showAlert = true
                                    if success {
                                        path.append(AppRoute.tabbar)
                                    }
                                }                        }) {
                            HStack {
                                Spacer()
                                Text("Next")
                                    .fontWeight(.semibold)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                Spacer()
                            }
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.56, green: 0.35, blue: 0.9),
                                        Color(red: 0.36, green: 0.54, blue: 0.96)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.top, 6)
                        
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.96))
                            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
                    )
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
                .padding(.top, 16)
            }
           // .navigationBarBackButtonHidden()
        }
        
        .alert("Status", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }

        if viewModel.isLoading {
            ProgressView("Saving...")
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
        }
    }
    
    // MARK: - BMI Calculation (simple)
    private func calculateBMI() -> String {
        guard let w = Double(weight),
              let hCm = Double(height),
              hCm > 0 else {
            return "--"
        }
        let hM = hCm / 100.0
        let bmi = w / (hM * hM)
        return String(format: "%.1f", bmi)
    }
    
    // MARK: - Reusable Header
    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(red: 0.45, green: 0.30, blue: 0.85))
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color(red: 0.22, green: 0.19, blue: 0.45))
            Spacer()
        }
        .padding(.top, 6)
    }
    
    // MARK: - Reusable Labeled Field
    private func labeledField(icon: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(placeholder)
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Color.gray.opacity(0.8))
                TextField(placeholder, text: text)
                    .keyboardType(.default)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
            )
            
        }
    }
    
    // MARK: - Obstetric Score UI
    private var obstetricScoreUI: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Marital Status
            VStack(alignment: .leading, spacing: 6) {
                Text("Marital Status")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Menu {
                    Button("Married") { maritalStatus = "Married" }
                    Button("Unmarried") { maritalStatus = "Unmarried" }
                } label: {
                    HStack {
                        Text(maritalStatus.isEmpty ? "Select status" : maritalStatus)
                            .foregroundColor(maritalStatus.isEmpty ? .gray : .primary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
                    )
                }
            }
            
            // Children picker only if married
            if maritalStatus == "Married" {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Number of Children")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Menu {
                        ForEach(childrenOptions, id: \.self) { count in
                            Button(count) { childrenCount = count }
                        }
                    } label: {
                        HStack {
                            Text(childrenCount.isEmpty ? "Select count" : childrenCount)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
                        )
                    }
                }
            }
        }
    }
}

struct PatientDetailsView_Previews: PreviewProvider {
    @State static var path = NavigationPath()
    
    static var previews: some View {
        PatientDetailsView(path: $path)
    }
}
