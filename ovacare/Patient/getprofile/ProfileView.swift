import SwiftUI

struct ProfileView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Binding var path: NavigationPath
    
    @StateObject private var viewModel = ProfileViewModel()

    // Alerts
    @State private var showLogoutAlert = false
    @State private var showDeleteAlert = false
    
    var body: some View {
        ZStack {
            
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.93, green: 0.88, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    
                    headerCard
                        .padding(.top, 8)
                    
                    profileCard
                    
                    actionList
                    
                    logoutButton
                        .padding(.top, 8)
                    
                    Spacer(minLength: 20)
                }
            }
            .onAppear {
                viewModel.fetchProfile()
            }

        }
        
        
        // 🔴 Logout Alert
        .alert("Logout",
               isPresented: $showLogoutAlert,
               actions: {
                   Button("Cancel", role: .cancel) { }
                   Button("Yes") {
                       print("Logout confirmed")
                       path.removeLast(path.count)
                       path.append(AppRoute.login)
                   }
               },
               message: {
                   Text("Are you sure you want to logout?")
               })
        
        // 🔴 Delete Account Alert (Destructive)
        .alert("Delete Account",
               isPresented: $showDeleteAlert,
               actions: {
                   Button("Cancel", role: .cancel) { }
                   Button("Delete", role: .destructive) {
                       print("Account deleted")
                       
                       // 👉 Call delete account API here
                       
                       path.removeLast(path.count)
                       path.append(AppRoute.login)
                   }
               },
               message: {
                   Text("This action is permanent. Your account and all associated data will be deleted.")
               })
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 26)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.63, green: 0.33, blue: 0.99),
                            Color(red: 0.79, green: 0.49, blue: 1.0)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Profile")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("Manage your account")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(20)
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Profile Card
    private var profileCard: some View {
        VStack(spacing: 16) {
            
            if let url = viewModel.profileImageURL,
               let imageURL = URL(string: url) {
                AsyncImage(url: imageURL) { img in
                    img.resizable()
                } placeholder: {
                    ProgressView()
                }
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 72, height: 72)
                    .overlay(
                        Text(viewModel.fullName.prefix(1))
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(.purple)
                    )
            }

            
            VStack(spacing: 4) {
                Text(viewModel.fullName)
                Text("Patient since \(viewModel.patientSince)")

            }
            
            VStack(alignment: .leading, spacing: 10) {
                infoRow(icon: "envelope.fill", text: viewModel.email)
                infoRow(icon: "phone.fill", text: viewModel.phone)
                infoRow(icon: "person.fill", text: "\(viewModel.age) years")

            }
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.05),
                radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
    }
    
    private func infoRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.purple)
                .frame(width: 20)
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.black)
        }
    }
    
    // MARK: - Action List
    private var actionList: some View {
        VStack(spacing: 14) {
            
            settingsRow(title: "Edit Profile", icon: "pencil") {
                path.append(AppRoute.editprofile)
            }
            
            settingsRow(title: "Delete Account", icon: "trash.fill", isDestructive: true) {
                showDeleteAlert = true
            }
        }
        .padding(.horizontal, 20)
    }
    
    private func settingsRow(
        title: String,
        icon: String,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(isDestructive ? .black : .purple)
                        .frame(width: 20)
                    
                    Text(title)
                        .font(.system(size: 15))
                        .foregroundColor(isDestructive ? .black: .black)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
            )
            .shadow(color: Color.black.opacity(0.04),
                    radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Logout Button
    private var logoutButton: some View {
        Button {
            showLogoutAlert = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right.fill")
                    .font(.system(size: 18, weight: .semibold))
                
                Text("Log Out")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.purple)
            )
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }
}

// MARK: - Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProfileView(path: .constant(NavigationPath()))
        }
    }
}
