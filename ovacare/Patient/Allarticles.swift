import SwiftUI

struct ArticleDetailsView: View {
    
    @Binding var path:NavigationPath
    
    let article: AwarenessArticlesView.Article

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
                VStack(alignment: .leading, spacing: 22) {

                    headerSection

                    Divider()

                    Text(articleBody(for: article.title))
                        .font(.system(size: 16))
                        .foregroundColor(.black.opacity(0.85))
                        .lineSpacing(7)
                }
                .padding(22)
            }
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
    }


    // MARK: Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(article.category.uppercased())
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(article.categoryColor)

            Text(article.title)
                .font(.title.bold())

            HStack(spacing: 6) {
                Image(systemName: "clock")
                Text(article.readTime)
            }
            .font(.system(size: 13))
            .foregroundColor(.gray)
        }
    }

    // MARK: Article Content
    private func articleBody(for title: String) -> String {

        switch title {

        case "Understanding PCOS: A Complete Guide":
            return """
Polycystic Ovary Syndrome (PCOS) is one of the most common hormonal disorders affecting women of reproductive age.

Symptoms may include irregular periods, excess hair growth, acne, weight gain, and fertility challenges.

PCOS is strongly linked to insulin resistance. Managing blood sugar through diet, exercise, and stress control can significantly reduce symptoms.

Early diagnosis empowers women to regain control of their health and fertility journey.
"""

        case "Diet Tips for Managing PCOS":
            return """
A nutritious diet is the foundation for managing PCOS naturally.

Choose foods rich in fiber such as vegetables, legumes, and whole grains. Prioritize lean proteins like eggs, fish, and tofu.

Avoid processed foods, sugary drinks, and refined carbohydrates as they spike insulin levels.

Eating balanced meals every 3–4 hours stabilizes hormones and boosts metabolism.
"""

        case "Exercise Routines for PCOS":
            return """
Physical activity improves insulin sensitivity and supports hormonal balance.

Ideal routines include brisk walking, yoga, resistance training, cycling, and swimming.

Aim for at least 30 minutes of activity five days per week.

Consistency is more important than intensity — small steps bring big results.
"""

        case "Mental Health & PCOS":
            return """
Living with PCOS can affect emotional wellbeing, leading to anxiety and mood changes.

Mindfulness practices like meditation, journaling, and breathing exercises reduce stress hormones.

Quality sleep and emotional support from friends or healthcare professionals play a crucial role in recovery.
"""

        default:
            return """
Some natural remedies such as spearmint tea, cinnamon, turmeric, and omega-3 supplements may help balance hormones.

Always consult your doctor before introducing supplements.

A holistic lifestyle approach yields the best results for managing PCOS naturally.
"""
        }
    }
}
