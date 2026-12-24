import SwiftUI

struct AIMealPlanView: View {

    @StateObject private var vm = AIMealViewModel()

    var body: some View {
        ZStack {

            LinearGradient(
                colors: [Color(red:0.93, green:0.88, blue:1), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                headerCard

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 14) {
                            ForEach(vm.messages) { msg in
                                chatBubble(msg)
                                    .id(msg.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: vm.messages.count) { _ in
                        if let lastId = vm.messages.last?.id {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }

                inputBar
                    .background(Color.white)
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("AI Meal Assistant")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)

            Text("Ask what food is best for you")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    Color(red:0.63, green:0.33, blue:0.99),
                    Color(red:0.79, green:0.49, blue:1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    // MARK: - Chat Bubble

    private func chatBubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.isUser { Spacer() }

            Text(message.text)
                .padding(12)
                .background(message.isUser ? Color.purple : Color.gray.opacity(0.15))
                .foregroundColor(message.isUser ? .white : .black)
                .cornerRadius(16)
                .frame(maxWidth: 260, alignment: message.isUser ? .trailing : .leading)

            if !message.isUser { Spacer() }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 12) {

            TextField("Ask your meal...", text: $vm.inputText)
                .padding(12)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(16)

            Button {
                vm.sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(10)
                    .background(
                        vm.inputText.isEmpty ? Color.gray : Color.purple
                    )
                    .clipShape(Circle())
            }
            .disabled(vm.inputText.isEmpty)
        }
        .padding()
    }
}
