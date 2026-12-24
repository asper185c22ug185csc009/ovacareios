import SwiftUI

struct MainTabView: View {
    @Binding var path: NavigationPath

    var body: some View {
        TabView {
            
            PatientDashboardView(path: $path)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            AIMealPlanView()
                .tabItem {
                    Image(systemName: "fork.knife")
                    Text("AI Meals")
                }
            
            MovementProgressView(path: $path)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
            
            ProfileView(path: $path)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        .accentColor(.purple)
    }
}

//// Preview
//struct MainTabView_Previews: PreviewProvider {
//    static var previews: some View {
//        MainTabView()   // ✅ now fine, no path needed
//    }
//}
