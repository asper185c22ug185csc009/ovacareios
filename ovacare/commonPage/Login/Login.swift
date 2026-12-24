import SwiftUI

enum UserRole: String, CaseIterable {
    case patient = "Patient"
    case doctor = "Doctor"
    
}

struct LoginView: View {
  
  
    @State private var isPasswordVisible: Bool = false
    @State private var alert: Bool = false
   
    
    @StateObject var viewModel = LoginViewModel() // LoginViewModel
    
    
    @Binding var path:NavigationPath
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.90, green: 0.86, blue: 0.98), // soft lavender
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer().frame(height: 30)
                
                // App title
                VStack(spacing: 8) {
                    Text("PCOS Management")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(red: 0.30, green: 0.15, blue: 0.50))
                    
                    Text("Login as Doctor or Patient to continue")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                
                // Role toggle
                roleToggle
                
                // Info text based on role
                Text(viewModel.selectedRole == .doctor ?
                     "Doctor can view patient reports, progress and appointments." :
                     "Patient can answer PCOS questions, track progress and view AI suggestions."
                )
                .font(.system(size: 13))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                
                // Input fields
                VStack(spacing: 16) {
                    IconTextField(
                        iconName: "person",
                        placeholder: "Email or Username",
                        text: $viewModel.email,
                        keyboardType: .emailAddress
                    )
                    
                    IconSecureField(
                        iconName: "lock",
                        placeholder: "Password",
                        text: $viewModel.password,
                        isPasswordVisible: $isPasswordVisible
                    )
                }
                .padding(.horizontal, 40)
                .padding(.top, 195)
                
               
           
                
                // Login button
                Button(action: {
           
                    viewModel.login { success, message in
                        if success == true {
                            if viewModel.selectedRole == .doctor {
                                path.append(AppRoute.doctorLogin)
                            }else {
                                path.append(AppRoute.patDetails)
                            }
                           
                        }else {
                            
                           
                            alert = true
                        }
                    }
                    
                 
                    
                }) {
                    Text("Login as \(viewModel.selectedRole.rawValue)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.68, green: 0.52, blue: 0.98),
                                    Color(red: 0.49, green: 0.32, blue: 0.85)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(18)
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                
                // Forgot / Sign up row
                HStack {
                    Button(action: {
                        path.append(AppRoute.forgotpassword)
                    }) {
                        Text("Forgot password?")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.49, green: 0.32, blue: 0.85))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        path.append(AppRoute.signup)
                    }) {
                        Text("Sign up")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.49, green: 0.32, blue: 0.85))
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .alert("ALERT!", isPresented: $alert) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text(viewModel.errorMessage ?? "")
                    }
        }
        .navigationBarBackButtonHidden()
    }
    
    // MARK: - Role Toggle
    private var roleToggle: some View {
        HStack(spacing: 0) {
            ForEach(UserRole.allCases, id: \.self) { role in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        viewModel.selectedRole = role
                    }
                }) {
                    Text(role.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(
                            viewModel.selectedRole == role
                            ? .white
                            : Color(red: 0.49, green: 0.32, blue: 0.85)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if viewModel.selectedRole == role {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(red: 0.68, green: 0.52, blue: 0.98),
                                                    Color(red: 0.49, green: 0.32, blue: 0.85)
                                                ],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 2)
                                } else {
                                    Color.clear
                                }
                            }
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.9))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color(red: 0.80, green: 0.75, blue: 0.95), lineWidth: 1)
        )
        .padding(.horizontal, 24)
    }
    
    // MARK: - Logic
   
}

// MARK: - Custom Icon Text Field

struct IconTextField: View {
    let iconName: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Background
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            
            HStack(spacing: 10) {
                Image(systemName: iconName)
                    .foregroundColor(Color(red: 0.49, green: 0.32, blue: 0.85))
                    .frame(width: 22)
                
                ZStack(alignment: .leading) {
                    // Floating label
                    Text(placeholder)
                        .font(.system(size: isFocused || !text.isEmpty ? 11 : 15))
                        .foregroundColor(isFocused || !text.isEmpty ? Color(red: 0.49, green: 0.32, blue: 0.85) : .gray)
                        .offset(y: (isFocused || !text.isEmpty) ? -18 : 0)
                        .scaleEffect((isFocused || !text.isEmpty) ? 1.0 : 1.05, anchor: .leading)
                        .animation(.easeOut(duration: 0.18), value: isFocused || !text.isEmpty)
                    
                    TextField("", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(.top, (isFocused || !text.isEmpty) ? 10 : 0)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .onAppear{
            
        }
        
    }
}

// MARK: - Custom Icon Secure Field

struct IconSecureField: View {
    let iconName: String
    let placeholder: String
    @Binding var text: String
    @Binding var isPasswordVisible: Bool
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            
            HStack(spacing: 10) {
                Image(systemName: iconName)
                    .foregroundColor(Color(red: 0.49, green: 0.32, blue: 0.85))
                    .frame(width: 22)
                
                ZStack(alignment: .leading) {
                    Text(placeholder)
                        .font(.system(size: isFocused || !text.isEmpty ? 11 : 15))
                        .foregroundColor(isFocused || !text.isEmpty ? Color(red: 0.49, green: 0.32, blue: 0.85) : .gray)
                        .offset(y: (isFocused || !text.isEmpty) ? -18 : 0)
                        .animation(.easeOut(duration: 0.18), value: isFocused || !text.isEmpty)
                    
                    Group {
                        if isPasswordVisible {
                            TextField("", text: $text)
                        } else {
                            SecureField("", text: $text)
                        }
                    }
                    .focused($isFocused)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding(.top, (isFocused || !text.isEmpty) ? 10 : 0)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeOut(duration: 0.15)) {
                        isPasswordVisible.toggle()
                    }
                }) {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
    }
}

// MARK: - Preview


