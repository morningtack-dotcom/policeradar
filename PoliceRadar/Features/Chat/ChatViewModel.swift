import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var draft = ""
    @Published var errorMessage: String?

    private let appState: AppState
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        appState.chatService.messagesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] messages in self?.messages = messages }
            .store(in: &cancellables)
    }

    func send() {
        let text = draft
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        Task {
            do {
                try await appState.chatService.send(text: text)
                draft = ""
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func report(_ message: ChatMessage) {
        Task { try? await appState.chatService.report(messageID: message.id) }
    }
}
