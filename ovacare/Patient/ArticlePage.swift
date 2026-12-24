import SwiftUI

struct ArticleDetailView: View {
    let article: AwarenessArticlesView.Article
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background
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
                    
                    // TOP
                    headerSection
                    
                    // Article Image
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 200)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundColor(.gray.opacity(0.5))
                        )
                        .padding(.horizontal, 20)
                    
                    // Article Content
                    VStack(alignment: .leading, spacing: 14) {
                        
                        HStack(spacing: 12) {
                            Text(article.category)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(article.categoryColor)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.system(size: 13))
                                Text(article.readTime)
                                    .font(.system(size: 13))
                            }
                            .foregroundColor(.gray)
                        }
                        
                        Text(article.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.top, 4)
                        
                        Text(dummyArticleText)
                            .font(.system(size: 15))
                            .foregroundColor(.black.opacity(0.8))
                            .lineSpacing(6)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                        .frame(height: 40)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        ZStack(alignment: .leading) {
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
                .frame(maxWidth: .infinity)
            
            VStack(alignment: .leading, spacing: 50) {
                
                
                Text("Article Details")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(30)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Dummy Article Text
    private var dummyArticleText: String {
        """
        Polycystic Ovary Syndrome (PCOS) is a hormonal imbalance affecting many women worldwide. Understanding the condition is the first step towards managing it effectively.

        These articles help you understand symptoms, treatment options, lifestyle changes, and self-care strategies. Learning more about PCOS empowers you to make healthier choices and improve your well-being.

        This guide explains:
        • What PCOS is  
        • Common symptoms  
        • Diet and exercise tips  
        • Treatment options  
        • Daily routines for better balance  

        Continue reading to explore helpful information and expert-backed advice.
        """
    }
}

//struct ArticleDetailView_Previews: PreviewProvider {
//    static var previews: some View {
//        NavigationStack {
//            ArticleDetailView(article:
//                AwarenessArticlesView.Article(
//                    title: "Understanding PCOS: A Complete Guide",
//                    category: "Education",
//                    readTime: "8 min read",
//                    categoryColor: .purple
//                )
//            )
//        }
//    }
//}
