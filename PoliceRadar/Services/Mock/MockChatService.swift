import Foundation
import Combine

final class MockChatService: ChatServiceProtocol {
    private let subject = CurrentValueSubject<[ChatMessage], Never>([])
    private var storage: [ChatMessage] = []
    private var lastSentTimestamps: [String: [Date]] = [:]
    private let currentUser: () -> User?
    private var weeklyResetTimer: Timer?

    var messagesPublisher: AnyPublisher<[ChatMessage], Never> { subject.eraseToAnyPublisher() }

    init(currentUser: @escaping () -> User?) {
        self.currentUser = currentUser
        scheduleWeeklyReset()
    }

    func send(text: String) async throws {
        guard let user = currentUser() else { throw AuthError.notAuthenticated }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 300 else { throw ChatError.tooLong }
        guard !ProfanityFilter.containsProfanity(trimmed) else { throw ChatError.profanity }

        let recent = lastSentTimestamps[user.id, default: []].filter { Date().timeIntervalSince($0) < 10 }
        guard recent.count < 5 else { throw ChatError.rateLimited }
        lastSentTimestamps[user.id] = recent + [Date()]

        let message = ChatMessage(authorID: user.id, authorUsername: user.username, text: trimmed)
        storage.append(message)
        subject.send(storage)
    }

    func report(messageID: String) async throws {
        guard let index = storage.firstIndex(where: { $0.id == messageID }) else { return }
        storage[index].reportCount += 1
        subject.send(storage)
    }

    /// На проде очистка чата ДОЛЖНА выполняться серверным cron (Cloud Function / Supabase Edge Function),
    /// а не клиентом — иначе не сработает, пока приложение закрыто (см. ТЗ §4).
    private func scheduleWeeklyReset() {
        weeklyResetTimer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.clearIfSunday()
        }
    }

    private func clearIfSunday() {
        let calendar = Calendar.current
        let now = Date()
        guard calendar.component(.weekday, from: now) == 1,
              calendar.component(.hour, from: now) == 0 else { return }
        storage.removeAll()
        subject.send(storage)
    }
}
