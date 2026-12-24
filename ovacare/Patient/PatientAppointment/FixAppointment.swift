import SwiftUI

struct FixAppointmentView: View {
    
    // MARK: - State
    @State private var selectedDate = Date()
    @State private var selectedTime: String? = nil
    @State private var selectedDoctor: String? = nil
    @StateObject private var viewModel = FixAppointmentViewModel()

    private let timeSlots: [String] = [
        "09:00 AM", "09:30 AM", "10:00 AM",
        "10:30 AM", "11:00 AM", "11:30 AM",
        "02:00 PM", "02:30 PM", "03:00 PM",
        "03:30 PM", "04:30 PM", "05:00 PM"
    ]
    
    private let doctors: [String] = [
        "Dr. Madhumitha"
        ]
        
    
    var isFormValid: Bool {
        selectedTime != nil && selectedDoctor != nil
    }
    
    // MARK: - Body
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
            
            VStack(spacing: 20) {
                
                
                // Title
                Text("Fix Doctor Appointment")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        
                        // MARK: Select Date
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "calendar")
                                    .foregroundColor(.purple)
                                    .font(.system(size: 18))
                                
                                Text("Select Date")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            
                            HStack {
                                DatePicker(
                                    "",
                                    selection: $selectedDate,
                                    displayedComponents: .date
                                )
                                .labelsHidden()
                                
                                Spacer()
                                
                                Image(systemName: "calendar.badge.plus")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white)
                            )
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.9))
                        )
                        .padding(.horizontal, 20)
                        
                        // MARK: Select Time
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "clock")
                                    .foregroundColor(.purple)
                                    .font(.system(size: 18))
                                
                                Text("Select Time")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            
                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                                spacing: 10
                            ) {
                                ForEach(timeSlots, id: \.self) { slot in
                                    Button {
                                        selectedTime = slot
                                    } label: {
                                        Text(slot)
                                            .font(.system(size: 13, weight: .medium))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(selectedTime == slot ?
                                                          Color.purple.opacity(0.15) :
                                                          Color.white)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(selectedTime == slot ?
                                                            Color.purple :
                                                            Color.clear,
                                                            lineWidth: 1)
                                            )
                                            .foregroundColor(.black)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.9))
                        )
                        .padding(.horizontal, 20)
                        
                        // MARK: Select Doctor
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.purple)
                                    .font(.system(size: 18))
                                
                                Text(" Doctor")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            
                            VStack(spacing: 8) {
                                ForEach(doctors, id: \.self) { doctor in
                                    Button {
                                        selectedDoctor = doctor
                                    } label: {
                                        HStack {
                                            Text(doctor)
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.black)
                                            
                                            Spacer()
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 14)
                                                .fill(selectedDoctor == doctor ?
                                                      Color.purple.opacity(0.12) :
                                                      Color.white)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(selectedDoctor == doctor ?
                                                        Color.purple :
                                                        Color.clear,
                                                        lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            
                            VStack {
                                if viewModel.isLoading {
                                    ProgressView().padding(.top,50)
                                }

                                if let msg = viewModel.successMessage {
                                    toastView(text: msg, color: .green)
                                        .onAppear {
                                            DispatchQueue.main.asyncAfter(deadline: .now()+2){
                                                viewModel.successMessage=nil
                                            }
                                        }
                                }

                                if let err = viewModel.errorMessage {
                                    toastView(text: err, color: .red)
                                        .onAppear {
                                            DispatchQueue.main.asyncAfter(deadline: .now()+2){
                                                viewModel.errorMessage=nil
                                            }
                                        }
                                }
                                Spacer()
                            }
                            .padding(.top,60)

                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.9))
                        )
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 30)
                    }
                }
                
                // MARK: Book Button
                Button(action: {
                    // handle booking logic here
                    let userId = UserDefaults.standard.integer(forKey: "USER_ID")

                    viewModel.bookAppointment(
                        patientId: userId,
                        doctorId: 7,   // replace with real doctor id mapping
                        selectedDate: selectedDate,
                        selectedTime: selectedTime ?? "",
                        notes: "General Consultation"
                    )

                }) {
                    Text("Book Appointment")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(isFormValid ? Color.purple : Color.purple.opacity(0.4))
                        )
                }
                .disabled(!isFormValid)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
   }
        }
        }
    
private func toastView(text: String, color: Color) -> some View {
    Text(text)
        .padding(.horizontal,20)
        .padding(.vertical,10)
        .background(color)
        .foregroundColor(.white)
        .cornerRadius(20)
    
}
    

    

struct FixAppointmentView_Previews: PreviewProvider {
    static var previews: some View {
        FixAppointmentView()
    }
}

