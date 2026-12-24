import SwiftUI

struct ExerciseVideosView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    
    // MARK: - UI MODEL
    struct ExerciseVideo: Identifiable {
        let id: String       // ← use DB id
        let title: String
        let duration: String
        let level: String
        let calories: String
        let url: String
    }

    @State private var searchText: String = ""
    @StateObject private var viewModel = GetVideosViewModel()
    // MARK: - MAPPED API → UI MODEL
    private var videos: [ExerciseVideo] {
        viewModel.videos.map {
            ExerciseVideo(
                id: $0.id,
                title: $0.title,
                duration: "5 min",
                level: "Beginner",
                calories: "120 cal",
                url: $0.video_url
            )
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    
                    headerCard.padding(.top, 8)
                    
                    Text("This Week")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 14) {
                        ForEach(videos, id: \.id) { video in
                            videoRow(video)
                        }

                    }
                    .padding(.horizontal, 16)
                    
                    Spacer().frame(height: 110)
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.fetchVideos() }
    }
    
    // MARK: - FILTER
    private var filteredVideos: [ExerciseVideo] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return videos }
        return videos.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
            || $0.level.localizedCaseInsensitiveContains(trimmed)
        }
    }
    
    // MARK: - BACKGROUND
    private var backgroundView: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.93, green: 0.88, blue: 1.0),
                Color.white
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    // MARK: - HEADER CARD
    private var headerCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.63, green: 0.33, blue: 0.99),
                            Color(red: 0.79, green: 0.49, blue: 1.0)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            HStack(spacing: 16) {
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Exercise Videos")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Stay active, stay healthy")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.95))
                }
                
                Spacer()
                
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.9))
                    
                    TextField("Search videos", text: $searchText)
                        .foregroundColor(.white)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.12))
                .cornerRadius(14)
                .frame(maxWidth: 220)
            }
            .padding(20)
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - VIDEO ROW
    // MARK: - VIDEO ROW
    private func videoRow(_ video: ExerciseVideo) -> some View {
        Button {
            if let url = URL(string: video.url) {
                UIApplication.shared.open(url)
            }
        } label: {
            videoRowContent(video)
        }
        .buttonStyle(.plain)
    }
    
    private func videoRowContent(_ video: ExerciseVideo) -> some View {
        HStack(spacing: 16) {
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.purple.opacity(0.06))
                    .frame(width: 60, height: 60)
                
                Circle()
                    .fill(Color.purple.opacity(0.15))
                    .frame(width: 34, height: 34)
                
                Image(systemName: "play.fill")
                    .foregroundColor(.purple)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(video.title)
                    .foregroundColor(.black)

                    .font(.system(size: 16, weight: .semibold))
                
                HStack(spacing: 16) {
                    Text(video.duration)
                    Text(video.level)
                    Text(video.calories)
                }
                .font(.system(size: 12))
                .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
    }
}
