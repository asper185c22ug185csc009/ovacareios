import SwiftUI

struct LogoutView: View {
    
    @Binding var path: NavigationPath     // 👈 Add this for navigation
    
    let userName: String = "Dr. Madhumitha"
    let userRole: String = "Gynecologist"
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.92, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                
                Text("Log Out")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.top, 40)
                
                Spacer()
                
                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.15))
                            .frame(width: 80, height: 80)
                        
                        Text(initials(from: userName))
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.purple)
                    }
                    
                    VStack(spacing: 4) {
                        Text(userName)
                            .font(.system(size: 18, weight: .semibold))
                        
                        Text(userRole)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    VStack(spacing: 6) {
                        Text("Are you sure you want to log out?")
                            .font(.system(size: 15, weight: .medium))
                        
                        Text("You’ll need to sign in again to access patient data and appointments.")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.06),
                                radius: 10, x: 0, y: 4)
                )
                .padding(.horizontal, 24)
                
                Spacer()
                
                VStack(spacing: 12) {
                    
                    // ⭐ LOGOUT BUTTON → navigate to Login
                    Button {
                        path.removeLast()   // close logout screen
                    } label: {
                        Text("Log Out")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.purple)
                            )
                    }
                    
                    Button("Cancel") {
                        
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.purple)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarBackButtonHidden(false)
    }
    
    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return String(letters)
    }
}

