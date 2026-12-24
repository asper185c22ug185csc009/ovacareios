import SwiftUI

struct PatientDashboardView: View {
    @Binding var path: NavigationPath
     @State private var showNotifications = false
    @State private var userName = ""

    private let gridColumns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            // FULL SCREEN BACKGROUND — Covers entire phone
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.purple.opacity(0.25),
                    Color.white.opacity(0.10)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                
                HStack {
                    Spacer()

                    Button {
                        showNotifications = true
                    } label: {
                        Image(systemName: "bell")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.purple)
                    }
                    .padding(.trailing, 22)
                    .sheet(isPresented: $showNotifications) {
                        PatientNotificationsView()
                    }
                }
                .padding(.top, 40)


                // 🔹 This needs GradientGreetingCard to be defined below
                GradientGreetingCard(greeting: "Welcome", name: userName)
                    .padding(.horizontal, 20)
                
                Text("Quick Actions")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.black.opacity(0.85))
                    .padding(.horizontal, 22)
                
                LazyVGrid(columns: gridColumns, spacing: 18) {
                    NavigationLink {
                        BaseQuestionView(totalQuestions: 10, questionText: "")
                    } label: {
                        QuickActionCard(icon: "doc.text", title: "Answer\nQuestionnaire", color: .purple)
                    }
                    
                    NavigationLink {
                        ExerciseVideosView()
                    } label: {
                        QuickActionCard(icon: "waveform.path.ecg", title: "Exercise\nVideos", color: .green)
                    }
                    
                    NavigationLink {
                        MenstrualCalendarView()                    } label: {
                        QuickActionCard(icon: "calendar", title: "Menstrual Calendar", color: .pink)
                    }

                    NavigationLink {
                        AwarenessArticlesView(path: $path)                    } label: {
                        QuickActionCard(icon: "book.closed", title: "Awareness Article", color: .teal)
                    }
                    
                    NavigationLink {
                        UploadReportView()                    } label: {
                        QuickActionCard(icon: "arrow.up.doc", title: "Upload Report", color: .blue)
                    }
                    
                    NavigationLink {
                        FixAppointmentView()    } label: {
                        QuickActionCard(icon: "clock", title: "Fix Appointment", color: .orange)
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 90)
            }
        }
        .onAppear {
            self.userName = UserDefaults.standard.string(forKey: "USER_NAME") ?? ""
        }
    }
}

// MARK: - Greeting card

struct GradientGreetingCard: View {
    let greeting: String
    let name: String
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.73, green: 0.38, blue: 1.0),
                            Color(red: 0.46, green: 0.27, blue: 0.96)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(0.15),
                        radius: 15, x: 0, y: 8)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(greeting)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                
                Text(name)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(20)
        }
        .frame(height: 120)
    }
}

// MARK: - Quick action card

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.black.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05),
                        radius: 12, x: 0, y: 6)
        )
    }
}




struct PatientNotificationsView: View {

    @StateObject private var viewModel = PatientNotificationsViewModel()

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

                Image(systemName: "bell.slash")
                    .font(.system(size: 50))
                    .foregroundColor(.gray.opacity(0.5))

                Text("No notifications yet")
                    .foregroundColor(.gray)
                    .padding(.top, 8)

                Spacer()
            }
            else {
                List {
                    ForEach(viewModel.notifications) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.sender_name)
                                .font(.system(size: 14, weight: .semibold))

                            Text(item.message)
                                .font(.system(size: 13))

                            Text(item.created_at)
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 6)
                        .onTapGesture {
                            viewModel.markAsRead(id: item.id)
                        }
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
