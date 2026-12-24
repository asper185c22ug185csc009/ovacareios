//
//  TabBar.swift
//  ovacare
//
//  Created by SAIL01 on 03/12/25.
//

import SwiftUI

struct DocMainTabView: View {
    
    @Binding var path:NavigationPath
    
    var body: some View {
        TabView {
            DoctorDashBoard(path: $path)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
        
//            PatientReportsView ().tabItem {
//                    Image(systemName: "folder.badge.plus")
//                    Text("Report")
//                }
//            
//            PatientProgressView()
//                .tabItem {
//                    Image(systemName:  "chart.line.uptrend.xyaxis")
//                    Text("Progress")
//                }
//            
            DoctorAppointmentsView(path: $path)
                .tabItem {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.purple)
                }
            LogoutView(path: $path)
                .tabItem {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Logout")
                }
        }
        .accentColor(.purple)
    }
}

//  BaseQuestionView.swift
//  ovacare
//
//  Created by SAIL01 on 05/12/25.
//




