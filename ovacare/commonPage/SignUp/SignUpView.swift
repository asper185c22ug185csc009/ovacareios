import SwiftUI

struct SignUpView: View {

  
    
   
    
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    
    @State private var errorMessage = ""
    @State private var alert: Bool = false
    
    @Binding var path:NavigationPath
    
    
    @StateObject var viewModel = SignupViewModel()
    
    
    var body: some View {
        ZStack {
            
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.90, green: 0.86, blue: 0.98),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                Spacer().frame(height: 30)
                
                // Title
                VStack(spacing: 6) {
                    Text("Create Account")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color(red: 0.30, green: 0.15, blue: 0.50))
                    
                    Text("Sign up as Doctor or Patient to get started")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                
                // 🔥 old type — Doctor / Patient segmented selector
                roleToggle
                
                // Info based on role
                Text(viewModel.selectedRole == .doctor
                     ? "Doctor account can manage patients, view reports and appointments."
                     : "Patient account can track PCOS progress and view AI suggestions."
                )
                .font(.system(size: 13))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                
                // Form Fields
                VStack(spacing: 14) {
                    
                    IconTextField(iconName: "person", placeholder: "Full Name", text: $viewModel.fullName)
                    IconTextField(iconName: "envelope", placeholder: "Email", text: $viewModel.email, keyboardType: .emailAddress)
                    IconTextField(iconName: "phone", placeholder: "Phone Number", text: $viewModel.phone, keyboardType: .phonePad)
                    
                    IconSecureField(iconName: "lock", placeholder: "Password", text: $viewModel.password, isPasswordVisible: $isPasswordVisible)
                    
                    IconSecureField(iconName: "lock.rotation", placeholder: "Confirm Password", text: $viewModel.confirmPassword, isPasswordVisible: $isConfirmPasswordVisible)
                }
                .padding(.horizontal, 32)
                .padding(.top, 12)
                
                // Error text
               
                
                // Sign Up Button
                Button {
                    
                    viewModel.signup { success, message in
                        if success == true {
                            errorMessage = message
                            if viewModel.selectedRole == .doctor {
                                alert = true
                            }else {
                                alert = true
                            }
                           
                        }else {
                            errorMessage = message
                            alert = true
                           
                        }
                    }
                   
                   
                } label: {
                    Text("Sign Up as \(viewModel.selectedRole.rawValue)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [
                                Color(red: 0.68, green: 0.52, blue: 0.98),
                                Color(red: 0.49, green: 0.32, blue: 0.85)
                            ], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(18)
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                
                // Already have account
                HStack {
                    Text("Already have an account?")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    
                    Button {
                        path.append(AppRoute .login)
                    } label: {
                        Text("Login")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.49, green: 0.32, blue: 0.85))
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            
                .alert("Alert", isPresented: $alert) {
                    Button("Cancel", role: .cancel) { }
                    Button("OK") {
                        path.append(AppRoute.login)
                       }
                } message: {
                    Text(errorMessage ?? "")
                }
            
        }
    }
    
    // MARK: 🔻 Old style segmented selection
    private var roleToggle: some View {
        HStack(spacing: 0) {
            ForEach(UserRole.allCases, id: \.self) { role in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        viewModel.selectedRole = role
                    }
                } label: {
                    Text(role.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(viewModel.selectedRole == role ? .white : Color(red: 0.49, green: 0.32, blue: 0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if viewModel.selectedRole == role {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(
                                            LinearGradient(colors: [
                                                Color(red: 0.68, green: 0.52, blue: 0.98),
                                                Color(red: 0.49, green: 0.32, blue: 0.85)
                                            ], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 2)
                                } else {
                                    Color.clear
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.9)))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(red: 0.80, green: 0.75, blue: 0.95), lineWidth: 1))
        .padding(.horizontal, 24)
    }
    
    // MARK: - Validation

}

