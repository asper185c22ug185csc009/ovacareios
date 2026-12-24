import SwiftUI

struct ForgotPasswordView: View {
//    @State private var username: String = ""
//    @State private var newPassword: String = ""
//    @State private var confirmPassword: String = ""
    
    @State private var isAnimatingBackground = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @StateObject var viewModel = ForgotViewModel()
    @Binding var path:NavigationPath

   
    var body: some View {
        ZStack {
            // MARK: - Lavender Gradient Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.92, blue: 1.0),  // very light lavender
                    Color(red: 0.88, green: 0.80, blue: 1.0)   // soft lavender
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // MARK: - Soft Animated Glow
//            Circle()
//                .fill(Color.white.opacity(0.5))
//                .blur(radius: 60)
//                .frame(width: 260, height: 260)
//                .offset(x: isAnimatingBackground ? 120 : -120,
//                        y: isAnimatingBackground ? -200 : -140)
//                .onAppear {
//                    withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
//                        isAnimatingBackground.toggle()
//                    }
//                }
            
            
            GeometryReader { geo in
                Circle()
                    .fill(Color.white.opacity(0.45))
                    .frame(width: 220, height: 220)
                    .blur(radius: 40)
                    .position(
                        x: isAnimatingBackground
                            ? geo.size.width * 0.85
                            : geo.size.width * 0.15,
                        y: isAnimatingBackground
                            ? geo.size.height * 0.15
                            : geo.size.height * 0.30
                    )
                    .onAppear {
                        isAnimatingBackground = true
                    }
                    .animation(
                        .easeInOut(duration: 6).repeatForever(autoreverses: true),
                        value: isAnimatingBackground
                    )
            }
            .ignoresSafeArea()

            VStack(spacing: 28) {
                // MARK: - Header
                VStack(spacing: 8) {
                    Text("Reset Password")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.60)) // deep lavender
                    
                    Text("Enter your username and create a new password to access your account.")
                        .font(.system(size: 20))
                        .foregroundColor(Color.black.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.top, 20)
                
                // MARK: - Card
                VStack(spacing: 30) {
                    
                    // Username
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Username")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.60))
                        
                        HStack(spacing: 10) {
                            Image(systemName: "person")
                                .font(.system(size: 16))
                                .foregroundColor(Color(red: 0.55, green: 0.42, blue: 0.86))
                            
                            TextField("Enter your email", text: $viewModel.email)
                                .autocapitalization(.none)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.9))
                        )
                        .shadow(radius: 4, y: 3)
                    }
                    
                    // New Password
                    VStack(alignment: .leading, spacing: 6) {
                        Text("New Password")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.60))
                        
                        HStack(spacing: 10) {
                            Image(systemName: "lock")
                                .font(.system(size: 16))
                                .foregroundColor(Color(red: 0.55, green: 0.42, blue: 0.86))
                            
                            SecureField("Enter new password", text: $viewModel.newPassword)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.9))
                        )
                        .shadow(radius: 4, y: 3)
                    }
                    
                    // Confirm Password
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Confirm Password")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.35, green: 0.24, blue: 0.60))
                        
                        HStack(spacing: 10) {
                            Image(systemName: "lock.rotation")
                                .font(.system(size: 16))
                                .foregroundColor(Color(red: 0.55, green: 0.42, blue: 0.86))
                            
                            SecureField("Re-enter new password", text: $viewModel.confirmPassword)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.9))
                        )
                        .shadow(radius: 4, y: 3)
                        
                        HStack {
                            Spacer()
                            Text(alertMessage)
                                .font(.callout)
                                .foregroundColor(alertMessage == "Password reset successfully" ? .green : .red)
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 4)

                            Spacer()
                        }
                    }
                    
                    // Reset Button
                    Button(action: {
                        viewModel.ForgotPassword { success, message in
                            if success {
                                alertMessage = message
                            }else {
                                alertMessage = message
                            }
                        }
                    }){
                        
                        Text("Update Password")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.64, green: 0.49, blue: 0.96),
                                        Color(red: 0.76, green: 0.60, blue: 0.98)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(18)
                            .shadow(radius: 6, y: 4)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.85))
                )
                .padding(.horizontal, 20)
                .shadow(radius: 10, y: 8)
                
                Spacer()
            }
            .padding(.top, 40)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Password Reset"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
        
    }
    
    // MARK: - Logic
    private func handleReset() {
        // Simple validation
        let trimmedUsername = viewModel.email.trimmingCharacters(in: .whitespaces)
        let trimmedNewPassword = viewModel.newPassword.trimmingCharacters(in: .whitespaces)
        let trimmedConfirmPassword = viewModel.confirmPassword.trimmingCharacters(in: .whitespaces)
        
        guard !trimmedUsername.isEmpty,
              !trimmedNewPassword.isEmpty,
              !trimmedConfirmPassword.isEmpty else {
            alertMessage = "Please fill all the fields."
            showAlert = true
            return
        }
        
        guard trimmedNewPassword == trimmedConfirmPassword else {
            alertMessage = "New password and confirm password do not match."
            showAlert = true
            return
        }
        
        // TODO: Call your API / backend here to actually reset the password
        alertMessage = "Your password has been updated successfully."
        showAlert = true
    }
}

//// MARK: - Preview
//struct ForgotPasswordView_Previews: PreviewProvider {
//    static var previews: some View {
//        ForgotPasswordView()
//    }
//}
