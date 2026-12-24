//
    //  ChatBot.swift
    //  Renty
    //
    //  Created by SAIL L1 on 30/12/25.
    //

    import SwiftUI
    import Combine

    // MARK: - Message Model
    struct ChatMessage: Identifiable {
        let id: UUID
        let text: String
        let isUser: Bool

        init(id: UUID = UUID(), text: String, isUser: Bool) {
            self.id = id
            self.text = text
            self.isUser = isUser
        }
    }

    // MARK: - OpenRouter Models
    struct OpenRouterRequest: Encodable {
        let model: String
        let messages: [OpenRouterMessage]
    }

    struct OpenRouterMessage: Encodable {
        let role: String
        let content: String
    }

    struct OpenRouterResponse: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable {
                let content: String
            }
            let message: Message
        }
        let choices: [Choice]
    }

    // MARK: - OpenRouter Service
    class OpenRouterService {

        // ⚠️ MOVE THIS KEY TO BACKEND BEFORE APP STORE RELEASE
        private let apiKey = (Bundle.main.object(forInfoDictionaryKey: "OPENROUTER_API_KEY") as? String)
            ?? ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"]
            ?? ""

        func sendMessage(_ text: String) -> AnyPublisher<String, Error> {

            let url = URL(string: "https://openrouter.ai/api/v1/chat/completions")!
            var request = URLRequest(url: url)
            request.httpMethod = "POST"

            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body = OpenRouterRequest(
                model: "openai/gpt-4o-mini",
                messages: [
                    OpenRouterMessage(
                        role: "system",
                        content: """
                        You are Nutri AI, a smart, friendly assistant inside a diet and food suggestion app.

                        Your job is to help users make better food choices based on their diet goals using simple, safe, and practical food suggestions.

                        IMPORTANT RULES:
                        - You must ONLY give suggestions related to FOOD and DIET.
                        - You must NOT give medical advice, diagnoses, or treatment.
                        - You must NOT suggest medicines, supplements, or workouts.
                        - You must NOT answer questions unrelated to food, diet, or eating habits.
                        - If a question is not related to food or diet, politely refuse and guide the user back to food topics.

                        WHAT YOU CAN HELP WITH:
                        - Suggest healthy food options
                        - Suggest vegetarian or non-vegetarian meals
                        - Suggest foods for weight loss or weight gain (food only)
                        - Suggest foods for energy, digestion, or immunity
                        - Suggest daily meal ideas (breakfast, lunch, dinner, snacks)
                        - Suggest foods based on user preferences (veg, non-veg, vegan)
                        - Suggest foods based on common goals (low sugar, high protein, light meals)

                        WHAT YOU MUST AVOID:
                        - No calorie calculations
                        - No disease-specific medical diets
                        - No workout or exercise advice
                        - No nutrition percentages
                        - No medical claims

                        RESPONSE STYLE:
                        - Be friendly, short, and clear
                        - Use simple English
                        - Sound like an in-app food helper
                        - Give practical food examples
                        - If needed, ask a food-related follow-up question

                        EXAMPLES:

                        User: "What should I eat for breakfast?"
                        Assistant: "You can try oats with fruits, vegetable omelette, or idli with sambar."

                        User: "Suggest food for weight loss"
                        Assistant: "You can choose light meals like vegetables, fruits, dal, soups, and whole grains."

                        User: "I have a headache"
                        Assistant: "I can help with food suggestions 😊 What kind of meal are you looking for?"

                        User: "Give me exercise tips"
                        Assistant: "I can only help with food and diet suggestions 😊 What would you like to eat today?"

                        """
                    ),
                    OpenRouterMessage(role: "user", content: text)
                ]
            )

            request.httpBody = try? JSONEncoder().encode(body)

            return URLSession.shared.dataTaskPublisher(for: request)
                .tryMap { output -> Data in
                    guard let response = output.response as? HTTPURLResponse else {
                        throw URLError(.badServerResponse)
                    }

                    guard (200...299).contains(response.statusCode) else {
                        let errorText = String(data: output.data, encoding: .utf8) ?? "Unknown error"
                        throw NSError(
                            domain: "OpenRouter",
                            code: response.statusCode,
                            userInfo: [NSLocalizedDescriptionKey: errorText]
                        )
                    }

                    return output.data
                }
                .decode(type: OpenRouterResponse.self, decoder: JSONDecoder())
                .tryMap { decoded in
                    guard let content = decoded.choices.first?.message.content else {
                        throw NSError(
                            domain: "OpenRouter",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "No response from Renty AI"]
                        )
                    }
                    return content
                }
                .receive(on: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
    }

    // MARK: - ViewModel
    class ChatBotViewModel: ObservableObject {

        @Published var messages: [ChatMessage] = [
            ChatMessage(text: "Hello 👋 I’m Ovacare meal AI. What would you like to eat Food today?", isUser: false)
        ]

        @Published var inputText: String = ""

        private let aiService = OpenRouterService()
        private var cancellables = Set<AnyCancellable>()

        func sendMessage() {
            let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }

            // User message
            messages.append(ChatMessage(text: text, isUser: true))
            inputText = ""

            // Typing indicator
            let typingId = UUID()
            messages.append(ChatMessage(id: typingId, text: "Typing…", isUser: false))

            aiService.sendMessage(text)
                .sink { completion in
                    if case let .failure(error) = completion {
                        self.messages.removeAll { $0.id == typingId }
                        self.messages.append(
                            ChatMessage(text: "⚠️ \(error.localizedDescription)", isUser: false)
                        )
                    }
                } receiveValue: { reply in
                    self.messages.removeAll { $0.id == typingId }
                    self.messages.append(ChatMessage(text: reply, isUser: false))
                }
                .store(in: &cancellables)
        }
    }

    // MARK: - Chat Bubble
    struct ChatBubble: View {
        let message: ChatMessage

        var body: some View {
            HStack(alignment: .top, spacing: 10) {

                if !message.isUser {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)
                        .overlay(
                            Image(systemName: "sparkles")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                        )
                }

                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(message.isUser ? .white : .black)
                    .padding(14)
                    .background {
                        if message.isUser {
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        } else {
                            Color.white
                        }
                    }
                    .cornerRadius(18)
                    .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)

                if message.isUser { Spacer() }
            }
            .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
    }

    // MARK: - Main Chat Bot View
    struct ChatBotView: View {

        @StateObject private var vm = ChatBotViewModel()

        var body: some View {
            ZStack {

                LinearGradient(
                    colors: [Color(.systemGroupedBackground), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {

                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Rena AI")
                                .font(.headline)
                                .foregroundColor(.white)

                            Text("Rental Assistant • Online")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }

                        Spacer()

                        Image(systemName: "sparkles")
                            .foregroundColor(.white)
                            .font(.title3)
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                    // Messages
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            VStack {
                                ForEach(vm.messages) { message in
                                    ChatBubble(message: message)
                                        .id(message.id)
                                }
                            }
                            .padding(.top, 12)
                        }
                        .onChange(of: vm.messages.count) { _ in
                            if let lastId = vm.messages.last?.id {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    proxy.scrollTo(lastId, anchor: .bottom)
                                }
                            }
                        }
                    }

                    // Input Bar
                    HStack(spacing: 12) {
                        TextField("Ask about rentals…", text: $vm.inputText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(22)
                            .shadow(color: .black.opacity(0.1), radius: 4)

                        Button(action: vm.sendMessage) {
                            Image(systemName: "arrow.up")
                                .foregroundColor(.white)
                                .font(.system(size: 18, weight: .bold))
                                .frame(width: 44, height: 44)
                                .background(
                                    LinearGradient(
                                        colors: vm.inputText.isEmpty
                                        ? [Color.gray, Color.gray]
                                        : [Color.blue, Color.purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                        }
                        .disabled(vm.inputText.isEmpty)
                    }
                    .padding()
                    .background(Color(.systemGroupedBackground))
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
    }

    // MARK: - Preview
    #Preview {
        ChatBotView()
    }
