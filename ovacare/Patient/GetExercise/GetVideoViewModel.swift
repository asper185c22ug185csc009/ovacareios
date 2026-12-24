import Foundation

class GetVideosViewModel: ObservableObject {

    @Published var videos: [VideoDTO] = []
    @Published var isLoading = false

    func fetchVideos() {

        guard let url = URL(string: ServiceApi.getVideos) else { return }

        URLSession.shared.dataTask(with: url) { data,_,_ in

            if let raw = data {
                print("RAW VIDEO RESPONSE:", String(decoding: raw, as: UTF8.self))
            }

            guard let data = data else { return }

            do {
                let result = try JSONDecoder().decode(VideosResponse.self, from: data)
                DispatchQueue.main.async {
                    self.videos = result.data
                }
            } catch {
                print("❌ VIDEO DECODE ERROR:", error)
            }

        }.resume()
    }

}

struct VideosResponse: Decodable {
    let success: Bool
    let data: [VideoDTO]
}

struct VideoDTO: Identifiable, Decodable {
    let id: String        // ← must be String (API sends String)
    let title: String
    let description: String
    let video_url: String
    let created_at: String?
    let status: String?
}
