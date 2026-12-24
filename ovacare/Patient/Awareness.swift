import SwiftUI

struct AwarenessArticlesView: View {

    struct Article: Identifiable, Hashable {
        let id = UUID()
        let title: String
        let category: String
        let readTime: String
        let categoryColor: Color
    }

    @Binding var path: NavigationPath

    private let articles: [Article] = [
        Article(title: "Understanding PCOS: A Complete Guide", category: "Education", readTime: "8 min read", categoryColor: .purple),
        Article(title: "Diet Tips for Managing PCOS", category: "Nutrition", readTime: "6 min read", categoryColor: .green),
        Article(title: "Exercise Routines for PCOS", category: "Fitness", readTime: "7 min read", categoryColor: .blue),
        Article(title: "Mental Health & PCOS", category: "Wellness", readTime: "5 min read", categoryColor: .pink),
        Article(title: "Natural Remedies for PCOS", category: "Alternative Medicine", readTime: "10 min read", categoryColor: .orange)
    ]

    var body: some View {
        ZStack {

            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.93, green: 0.88, blue: 1.0),
                    Color.white
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {

                    headerCard
                        .padding(.top, 8)

                    VStack(spacing: 14) {
                        ForEach(articles) { article in
                            Button {
                                path.append(AppRoute.articleDetails(article))
                            } label: {
                                articleRow(article)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 20)
                }
            }
        }
        .navigationTitle("Awareness")
    }

    // MARK: Header
    private var headerCard: some View {
        ZStack(alignment: .bottomLeading) {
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

            VStack(alignment: .leading, spacing: 12) {
                Text("Awareness Articles")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)

                Text("Stay informed about PCOS")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(30)
        }
        .padding(.horizontal, 16)
    }

    // MARK: Article Row
    private func articleRow(_ article: Article) -> some View {
        HStack(spacing: 14) {

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.06))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "photo")
                        .foregroundColor(.gray.opacity(0.5))
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 12) {
                    Text(article.category)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(article.categoryColor)

                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                        Text(article.readTime)
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray.opacity(0.6))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}
