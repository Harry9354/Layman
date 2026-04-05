import Foundation
import Combine
import SwiftUI

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messageText: String = ""
    @Published var messages: [Message] = [
        Message(text: "Hi, I'm Layman! Ask me anything about business, tech, and startups.", isUser: false)
    ]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func sendMessage(_ rawText: String) {
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        guard !isLoading else { return }

        errorMessage = nil
        messages.append(Message(text: text, isUser: true))
        messageText = ""
        isLoading = true

        Task {
            do {
                let answer = try await AIChatService.shared.generateAnswer(messages: messages)
                messages.append(Message(text: answer.isEmpty ? "I couldn't generate an answer." : answer, isUser: false))
            } catch {
                let msg = (error as NSError).userInfo[NSLocalizedDescriptionKey] as? String
                messages.append(Message(text: msg ?? "Something went wrong while generating the answer.", isUser: false))
            }
            isLoading = false
        }
    }
}

