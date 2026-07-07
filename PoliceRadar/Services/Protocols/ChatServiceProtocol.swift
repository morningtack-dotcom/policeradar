import Foundation
import Combine

protocol ChatServiceProtocol {
    var messagesPublisher: AnyPublisher<[ChatMessage], Never> { get }
    func send(text: String) async throws
    func report(messageID: String) async throws
}

enum ChatError: LocalizedError {
    case profanity
    case tooLong
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .profanity: return "Сообщение нарушает правила чата"
        case .tooLong: return "Сообщение слишком длинное"
        case .rateLimited: return "Слишком много сообщений, подождите немного"
        }
    }
}
