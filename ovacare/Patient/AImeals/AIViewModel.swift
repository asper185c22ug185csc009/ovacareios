import SwiftUI
import Combine

class AIMealViewModel: ObservableObject {

    @Published var messages: [ChatMessage] = [
        ChatMessage(text: "Hi 👋 What would you like to eat today?", isUser: false)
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
