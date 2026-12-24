import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss
    
    
    @StateObject private var viewModel = EditProfileViewModel()

    // MARK: - Personal Info
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = "+1 234 567 8900"
    @State private var age: String = "28"

    // MARK: - Health Info
    @State private var height: String = "165"
    @State private var weight: String = "68"
    @State private var bloodType: String = ""

    // MARK: - Profile Photo
    @State private var showImagePicker = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImage: UIImage? = nil

    private let bloodTypes = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]

    var body: some View {
        ZStack {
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
                    headerCard.padding(.top, 8)
                    avatarCard
                    personalInfoCard
                    healthInfoCard
                    buttonsSection
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                }
            }
        }
        .overlay(
            VStack {
                if let msg = viewModel.successMessage {
                    toastView(text: msg, color: .green)
                }
                if let err = viewModel.errorMessage {
                    toastView(text: err, color: .red)
                }
                Spacer()
            }
            .padding(.top, 50)
        )

        
        
    }

    // MARK: - Header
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
                Text("Edit Profile")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)

                Text("Update your information")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(30)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Avatar with Gallery Picker
    private var avatarCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 80, height: 80)

                if let image = profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(Circle())
                } else {
                    Text("S")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(Color.purple)
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showImagePicker = true
                        } label: {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color.purple)
                                )
                        }
                        .offset(x: 6, y: 6)
                    }
                }
            }
            .frame(width: 90, height: 90)

            Text("Tap to change profile picture")
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)

        .photosPicker(isPresented: $showImagePicker,
                      selection: $selectedItem,
                      matching: .images)
        .onChange(of: selectedItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    profileImage = uiImage
                }
            }
        }
    }

    // MARK: - Personal Info
    private var personalInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Personal Information")
                .font(.system(size: 15, weight: .semibold))

            labeledField("Full Name", text: $fullName)
            labeledField("Email", text: $email, keyboard: .emailAddress)
            labeledField("Phone Number", text: $phoneNumber, keyboard: .phonePad)
            labeledField("Age", text: $age, keyboard: .numberPad)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
        .padding(.horizontal, 16)
    }

    // MARK: - Health Info
    private var healthInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Health Information")
                .font(.system(size: 15, weight: .semibold))

            labeledField("Height (cm)", text: $height, keyboard: .numberPad)
            labeledField("Weight (kg)", text: $weight, keyboard: .numberPad)

            Menu {
                ForEach(bloodTypes, id: \.self) { type in
                    Button(type) { bloodType = type }
                }
            } label: {
                HStack {
                    Text(bloodType.isEmpty ? "Select blood type" : bloodType)
                    Spacer()
                    Image(systemName: "chevron.down")
                }
                .padding()
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.4)))
                .foregroundColor(Color.black)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
        .padding(.horizontal, 16)
    }

    private var buttonsSection: some View {
        VStack(spacing: 10) {
            Button {
                viewModel.updateProfile(
                    fullName: fullName,
                    email: email,
                    phone: phoneNumber,
                    age: age,
                    height: height,
                    weight: weight,
                    bloodType: bloodType,
                    profileImage: profileImage
                )
            } label: {
                Text(viewModel.isSaving ? "Saving..." : "Save Changes")
            }
            .disabled(viewModel.isSaving)
            .opacity(viewModel.isSaving ? 0.6 : 1)

                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .foregroundColor(.white)
                .cornerRadius(16)

            Button("Cancel") { dismiss() }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .foregroundColor(.red)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray.opacity(0.25)))
        }
    }

    private func labeledField(_ title: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.caption).foregroundColor(.gray)
            TextField("", text: text)
                .keyboardType(keyboard)
                .padding()
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.25)))
        }
    }
    private func toastView(text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(20)
            .shadow(radius: 4)
            .transition(.move(edge: .top).combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        viewModel.successMessage = nil
                        viewModel.errorMessage = nil
                    }
                }
            }
    }

}

