//
//  NavigationStack.swift
//  ovacare
//
//  Created by SAIL01 on 04/12/25.
//

import SwiftUI



enum AppRoute: Hashable {
 
    case login
    case signup
    case patDetails
    case patDashboard
    case pcosQuestions
    case tabbar
    case doctorLogin
    case forgotpassword
    //case doctorAppointments
    case saveprogress
    case editprofile
    case articleDetails(AwarenessArticlesView.Article)
    case doctorAppointments
        case doctorPatientHub(Int)          // 👈 ONLY patientId
        case doctorPatientReports(Int)
        case doctorPatientProgress(Int)
        case doctorPatientCalendar(Int)
   
}



struct PatientNavigationView: View {
    
    @State private var path = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
            
            StartView(path: $path)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .login:
                        LoginView(path: $path)
                        
                    case .signup:
                        SignUpView(path: $path)
                        
                    case .patDetails:
                        PatientDetailsView(path: $path)
                        
                    case .patDashboard:
                        PatientDashboardView(path:$path)   // 👈 change to accept path
                        
                    case .pcosQuestions:
                        BaseQuestionView(                 // 👈 your question screen
                            totalQuestions: 10,
                            questionText: ""
                        )
                    case .tabbar:
                        MainTabView(path: $path)
                        
                   case .doctorLogin:
                        DocMainTabView(path: $path)
                        
                    case .forgotpassword:
                        ForgotPasswordView(path: $path)
                        
//                  case .doctorAppointments:
//                       DoctorAppointmentsView(path: $path)
//                        
                    case .saveprogress:
                        DailyProgressEntryView(path: $path)
                        
                    case .editprofile:
                        EditProfileView(path: $path)
                        
                    case .articleDetails(let article):
                        ArticleDetailsView(path: $path,article: article)

                    case .doctorAppointments:
                        DoctorAppointmentsView(path: $path)

                    case .doctorPatientHub(let patientId):
                        PatientDetailHubView(patientId: patientId, path: $path)

                    case .doctorPatientReports(let id):
                        DoctorReportsView(patientId: id)

                    case .doctorPatientProgress(let id):
                        DoctorProgressView(patientId: id)

                    case .doctorPatientCalendar(let id):
                        DoctorCalendarView(patientId: id)


                       
        
                    
                        
                    
                    }
                }
        }
    }
}





//struct LoginScreen: View {
//    
//  
//    @Binding var path: NavigationPath
//    
//    
//      var body: some View {
//     
//        
//                VStack {
//                
//                
//                Button(action: {
//                            path.append(AppRoute.signup)
//                        }) {
//                            Text("Login")
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Color(#colorLiteral(red: 0.0, green: 0.75, blue: 0.65, alpha: 1.0)))
//                                .foregroundColor(.white)
//                                .cornerRadius(12)
//                        }
//    
//    
//    }
//    
//    }
//    
//    
//    
//    
//    
//    
//    
//    
//    
//                        }
