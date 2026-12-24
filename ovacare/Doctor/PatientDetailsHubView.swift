import SwiftUI

struct PatientDetailHubView: View {

    let patientId: Int
    @Binding var path: NavigationPath

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.93, blue: 1.0), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {

                headerCard

                VStack(spacing: 16) {
                    hubCard(title: "Patient Reports",
                            icon: "doc.text.fill") {
                        path.append(AppRoute.doctorPatientReports(patientId))
                    }

                    hubCard(title: "Daily Progress",
                            icon: "chart.bar.fill") {
                        path.append(AppRoute.doctorPatientProgress(patientId))
                    }

                    hubCard(title: "Menstrual Calendar",
                            icon: "calendar.circle.fill") {
                        path.append(AppRoute.doctorPatientCalendar(patientId))
                    }
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .padding(.top, 20)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Patient Profile")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.9))

            Text("Patient ID \(patientId)")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.purple, Color(red: 0.7, green: 0.45, blue: 1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .padding(.horizontal, 20)
        .shadow(color: .purple.opacity(0.25), radius: 8, x: 0, y: 4)
    }

    private func hubCard(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(.purple)

                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding(18)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color.white))
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
        }
    }
}
