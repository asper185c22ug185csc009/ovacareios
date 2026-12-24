import SwiftUI

struct StartView: View {
    
    @State private var animate = false
    @Binding var path: NavigationPath
    
    var body: some View {
        ZStack {
            
            // MARK: Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(#colorLiteral(red: 0.93, green: 0.88, blue: 0.99, alpha: 1)),
                    Color(#colorLiteral(red: 0.85, green: 0.70, blue: 0.98, alpha: 1))
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            
            VStack {
                
                Spacer()   // Push content to center
                
                // MARK: Center Image + Title
                VStack(spacing: 20) {
                    
                    Image("ovarylogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 250, height: 250)
//                        .scaleEffect(animate ? 1.05 : 1.0)
//                        .animation(.easeInOut(duration: 1.2).repeatForever(), value: animate)
                    
                    Text("OvaCare")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.purple.opacity(0.90))
                }
                
                Spacer()   // Push button to bottom
                
                // MARK: Get Started Button
                Button(action: {
                    path.append(AppRoute.login)
                }) {
                    Text("Get Started")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [.purple, .blue.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: .purple.opacity(0.4), radius: 8, x: 0, y: 6)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            animate = true
        }
    }
}
