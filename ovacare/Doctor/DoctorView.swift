import SwiftUI

// -------------------- Doctor Appointments --------------------
struct DoctorpatientAppointmentsView: View {
    var body: some View {
        VStack {
            Text("Appointments")
                .font(.title2).bold()
            Spacer()
        }
        .padding()
    }
}

// -------------------- Doctor Reports --------------------


import SwiftUI

struct DoctorReportsView: View {

    let patientId: Int
    let doctorId: Int = 7  // replace with logged in doctor id

    @StateObject private var viewModel = DoctorReportsViewModel()

    var body: some View {
        VStack(spacing:16){

            headerCard

            VStack(spacing:12){
                ForEach(viewModel.reports) { report in
                    reportRow(report.file_name, formatDate(report.upload_date))
                        .onTapGesture {
                            if let url = URL(string: report.file_url) {
                                UIApplication.shared.open(url)
                            }
                        }
                }
            }
            .padding(.horizontal,16)

            Spacer()
        }
        .background(Color(red:0.96,green:0.93,blue:1).ignoresSafeArea())
        .navigationTitle("Patient Reports")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchReports(patientId: patientId, doctorId: doctorId)
        }
    }

    // MARK: - HEADER CARD
    private var headerCard: some View {
        HStack{
            Text("Patient Reports")
                .font(.headline)
                .foregroundColor(.white)
            Spacer()
        }
        .padding()
        .background(LinearGradient(colors:[.purple,.purple.opacity(0.7)],
                                   startPoint:.leading,endPoint:.trailing))
        .cornerRadius(20)
        .padding(.horizontal,16)
    }

    // MARK: - REPORT ROW (UI UNCHANGED)
    private func reportRow(_ title:String,_ date:String)->some View{
        HStack{
            Image(systemName:"doc.text")
                .foregroundColor(.purple)
            VStack(alignment:.leading){
                Text(title).bold()
                Text(date).font(.caption).foregroundColor(.gray)
            }
            Spacer()
            Image(systemName:"chevron.right").foregroundColor(.gray)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius:14).fill(Color.white))
    }

    private func formatDate(_ date: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let d = f.date(from: date) {
            f.dateFormat = "MMM d, yyyy"
            return f.string(from: d)
        }
        return date
    }
}

// -------------------- Doctor Progress --------------------


import SwiftUI

struct DoctorProgressView: View {
    @StateObject private var viewModel = DoctorProgressViewModel()

    let patientId: Int

    private var metrics: [(String,String,String)] {
        [
            ("Steps", "\(viewModel.stats?.steps ?? 0)", "figure.walk"),
            ("Weight", "\(viewModel.stats?.weight ?? "0") kg", "scalemass"),
            ("Sleep", "\(viewModel.stats?.sleep_hours ?? "0") hrs", "bed.double.fill"),
            ("Exercise", "\(viewModel.stats?.exercise_minutes ?? 0) min", "flame.fill"),
            ("Height", "\(viewModel.stats?.height ?? "0") cm", "ruler"),
            ("Calories", "\(viewModel.stats?.calories ?? 0) kcal", "bolt.fill")
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                headerCard

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(metrics, id: \.0) { item in
                        progressCard(title: item.0, value: item.1, icon: item.2)
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 30)
            }
            .padding(.top, 20)
        }
        .onAppear {
            viewModel.fetchProgress(patientId: patientId)
        }

        .background(Color(red: 0.96, green: 0.93, blue: 1.0).ignoresSafeArea())
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Patient Progress")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.9))

            Text("Patient ID \(patientId)")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [.purple, Color(red:0.7,green:0.45,blue:1)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(24)
        .padding(.horizontal, 20)
    }

    private func progressCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(.purple)

            Text(title).font(.system(size: 13)).foregroundColor(.gray)
            Text(value).font(.system(size: 18, weight: .bold))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white))
    }
}

// -------------------- Doctor Calendar --------------------

import SwiftUI

struct DoctorCalendarView: View {
    @StateObject private var viewModel = DoctorCalendarViewModel()
    
    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: viewModel.displayedMonth)
    }


    let patientId: Int

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.93, blue: 1.0), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {

                    welcomeCard

                    Text(monthTitle)
                        .font(.system(size: 18, weight: .semibold))
                    Text("Patient ID: \(patientId)")
                        .foregroundColor(.gray)

                    DoctorCalendarGrid(days: viewModel.highlightedDays, month: viewModel.displayedMonth)

                    Spacer(minLength: 30)
                }
                .onAppear {
                    viewModel.fetch(patientId: patientId)

                }

                .padding(.top, 20)
            }
        }
        .navigationTitle("")
    }

    // MARK: - Header Card (INSIDE VIEW)
    private var welcomeCard: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.63, green: 0.33, blue: 0.99),
                    Color(red: 0.79, green: 0.49, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("Menstrual Calendar")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)

                Text("Patient \(patientId)")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(22)
        }
        .frame(height: 110)
        .cornerRadius(22)
        .padding(.horizontal, 20)
        .shadow(color: Color.purple.opacity(0.25), radius: 8, x: 0, y: 4)
    }
}

struct CalendarMockView: View {
    let days = [1,2,3,4,5,17,18,19,20]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
            ForEach(1...31, id:\.self) { day in
                ZStack {
                    Circle()
                        .fill(days.contains(day) ? Color.purple : Color.clear)
                        .frame(width: 34, height: 34)

                    Text("\(day)")
                        .foregroundColor(days.contains(day) ? .white : .black)
                }
            }
        }
    }
}


