  
  import SwiftUI

// MARK: - Model
struct Patient: Identifiable, Hashable {
    let id: Int
    let initials: String
    let name: String
    let profileImage: String?   // ⬅ ADD THIS
    let status: String
    let lastUpdated: String
    let statusColor: Color
}

// MARK: - Doctor Dashboard (uses parent path to navigate)

struct DoctorDashBoard: View {
    
//    @State private var expandedPatientID: Int? = nil
    // <- must be passed from parent NavigationStack
    @State private var showNotifications = false
    @Binding var path: NavigationPath
    @StateObject private var viewModel = AllPatientsViewModel()
    @State private var doctorName = ""

    // Sample patients
//    private let patients: [Patient] = [
//        Patient(id: 1, initials: "S", name: "Sarah Johnson", status: "Moderate", lastUpdated: "2 days ago", statusColor: .orange),
//        Patient(id: 2, initials: "E", name: "Emma Wilson", status: "Vital", lastUpdated: "5 days ago", statusColor: .red),
//        Patient(id: 3, initials: "O", name: "Olivia Brown", status: "Stable", lastUpdated: "1 week ago", statusColor: .teal)
//    ]
//    
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.96, green: 0.93, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            
            VStack(spacing: 5) {
                
                HStack() {
                    // Notifications button — opens sheet
                    
                    Spacer()
                    
                    HStack(spacing: 25) {
                        // Notifications button — opens sheet
                        Button {
                            showNotifications = true
                        } label: {
                            Image(systemName: "bell.badge")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.purple)
                        }
                        
//                        Button {
//                            // Append the typed route to the parent NavigationPath
//                            //path.append(AppRoute.doctorAppointments)
//                        } label: {
//                            Image(systemName: "calendar.badge.clock")
//                                .font(.system(size: 18, weight: .semibold))
//                                .foregroundColor(.purple)
//                        }
                    }
                    
                    //.background(Color.green)
                    
                    
                    
                }
                .frame(width: 350,height: 40)
                // .background(Color.red)
                
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Header card
                        headerCard
                        
                        // My Patients
                        myPatientsSection
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.top, 16)
                }
            }
            .onAppear {
                viewModel.fetchAllPatients()
                self.doctorName = UserDefaults.standard.string(forKey: "USER_NAME") ?? ""
            }
        }
        .navigationTitle("") // keep empty if you prefer custom header
        
        
        
        // sheet for notifications (keeps original behaviour)
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
        }
    }
    
    // MARK: - Header
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome Back, Dr.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.9))
            
            Text(doctorName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.purple,
                    Color(red: 0.70, green: 0.45, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .padding(.horizontal, 16)
        .shadow(color: Color.purple.opacity(0.25), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - My Patients Section
    private var myPatientsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("My Patients")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button {
                    // handle View All tap
                } label: {
                    Text("View All")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.purple)
                }
            }
            
            VStack(spacing: 10) {
                ForEach(viewModel.patients) { patient in
                    patientRow(patient)
                }

            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 16)
    }
    
    @ViewBuilder
    private func patientAvatar(_ patient: Patient) -> some View {
        if let img = patient.profileImage, let url = URL(string: img) {
            AsyncImage(url: url) { image in
                image.resizable()
            } placeholder: {
                Circle().fill(Color.purple.opacity(0.2))
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
        } else {
            Circle()
                .fill(Color.purple.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(patient.initials)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.purple)
                )
        }
    }

    
    
    // MARK: - Patient Row (Expandable)
    private func patientRow(_ patient: Patient) -> some View {

        Button {
            path.append(AppRoute.doctorPatientHub(patient.id))
        } label: {

            HStack(spacing: 12) {
//
//                Circle()
//                    .fill(Color.purple.opacity(0.2))
//                    .frame(width: 40, height: 40)
//                    .overlay(
//                        Text(patient.initials)
//                            .font(.system(size: 16, weight: .semibold))
//                            .foregroundColor(.purple)
//                    )
                patientAvatar(patient)

                VStack(alignment: .leading, spacing: 4) {
                    Text(patient.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.black)

                    HStack(spacing: 6) {
                        Text(patient.status)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)

                        Text("•").foregroundColor(.gray)

                        Text(patient.lastUpdated)
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

//                Image(systemName: "chevron.right")
//                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
            )
        }
    }

    // MARK: - Doctor Action Button
    private func doctorAction(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.purple)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.purple)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.purple.opacity(0.08))
            )
        }
    }
    
    
    // MARK: - Notifications View (simple sheet)
   

    struct NotificationsView: View {

        @StateObject private var viewModel = DoctorNotificationsViewModel()

        var body: some View {
            VStack {
                HStack {
                    Text("Notifications")
                        .font(.title2)
                        .bold()
                    Spacer()
                }
                .padding()

                if viewModel.isLoading {
                    ProgressView()
                    Spacer()
                }
                else if viewModel.notifications.isEmpty {
                    Spacer()
                    Text("No new notifications")
                        .foregroundColor(.gray)
                    Spacer()
                }
                else {
                    // ⬇️ THIS PART REPLACE
                    List(viewModel.notifications) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.sender_name)
                                .font(.system(size: 14, weight: .semibold))
                            Text(item.message)
                                .font(.system(size: 13))
                            Text(item.created_at)
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical,6)
                        .onTapGesture {
                            viewModel.markAsRead(id: item.id)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .onAppear {
                viewModel.fetchNotifications()
            }
        }
    }


//    struct DoctorDashBoard_Previews: PreviewProvider {
//        @State static var previewPath = NavigationPath()
//        
//        static var previews: some View {
//            NavigationStack(path: $previewPath) {
//                DoctorDashBoard(path: $previewPath)
//            }
//        }
//    }
}
