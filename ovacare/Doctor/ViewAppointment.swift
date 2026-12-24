import SwiftUI

// MARK: - Model
struct DoctorAppointmentUI: Identifiable {

    let id: Int
    let initials: String
    let patientName: String
    let date: String
    let time: String
    let status: String
    let color: Color

    init(db: DoctorAppointmentItem) {
        self.id = db.id
        self.patientName = db.patient_name
        self.date = db.appointment_date
        self.time = db.appointment_time
        self.status = db.status
        
       


        let parts = db.patient_name.split(separator: " ")
        self.initials = parts.prefix(2).map { String($0.first!) }.joined()

        let colors: [Color] = [.purple.opacity(0.25), .blue.opacity(0.25),
                               .pink.opacity(0.25), .green.opacity(0.25)]
        self.color = colors.randomElement()!
    }
}



//enum AppointmentDecision {
//    case pending
//    case accepted
//    case rejected
//}

// MARK: - Main View

struct DoctorAppointmentsView: View {
    @Binding var path:NavigationPath
    @StateObject private var viewModel = DoctorAppointmentsViewModel()

    
    var body: some View {
        ZStack {
            // Light lavender → white
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.92, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                
                // MARK: Header
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.12))
                            .frame(width: 38, height: 38)
                        
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Appointments")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text("View all scheduled appointments")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(viewModel.appointments.count) Total")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.purple)
                        
                        Text("Appointments")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // MARK: List (No white box)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(viewModel.uiAppointments) { appt in
                            AppointmentRow(
                                appointment: appt,
                                onAccept: {
                                    viewModel.updateStatus(appointmentId: appt.id, status: "accepted")
                                },
                                onReject: {
                                    viewModel.updateStatus(appointmentId: appt.id, status: "rejected")
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .onAppear {
                    viewModel.fetchAppointments(status: "pending")
                }

                .onAppear {
                    viewModel.fetchAppointments(status: "pending")
                }
            }
        }
        .navigationTitle("Appointments")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - ROW (Clean & Minimal)

struct AppointmentRow: View {

    let appointment: DoctorAppointmentUI
    let onAccept: () -> Void
    let onReject: () -> Void

    @State private var decision: String? = nil   // accepted / rejected

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            // MARK: Header Row
            HStack(spacing: 12) {

                Circle()
                    .fill(appointment.color)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(appointment.initials)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.purple)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(appointment.patientName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.black)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(appointment.date)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.black)
                    Text(appointment.time)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
            }

            // MARK: Buttons / Status
            if decision == nil {

                HStack(spacing: 12) {

                    Button {
                        decision = "accepted"
                        onAccept()
                    } label: {
                        Text("Accept")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 18)
                            .background(Capsule().fill(Color.purple))
                    }

                    Button {
                        decision = "rejected"
                        onReject()
                    } label: {
                        Text("Reject")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.red)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 18)
                            .background(
                                Capsule().strokeBorder(Color.red, lineWidth: 1)
                            )
                    }

                }

            } else {

                Text(decision!.capitalized)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(decision == "accepted" ? .purple : .red)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.55))
        )
        .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 2)
    }
}

//// MARK: - Preview

//struct DoctorAppointmentsView_Previews: PreviewProvider {
//    static var previews: some View {
//        NavigationStack {
//            DoctorAppointmentsView()
//        }
//    }
//}
