import Foundation

/// Абстракция авторизации. Реальная реализация (Firebase Auth / Supabase / кастомный backend)
/// должна хэшировать пароль на сервере (bcrypt/argon2) и никогда не передавать/хранить его в открытом виде.
protocol AuthServiceProtocol {
    func register(username: String, password: String) async throws -> User
    func login(username: String, password: String) async throws -> User
    func restoreSession() async -> User?
    func logout()
    func deleteAccount() async throws
}

enum AuthError: LocalizedError {
    case usernameTaken
    case invalidCredentials
    case weakPassword
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .usernameTaken: return "Это имя пользователя уже занято"
        case .invalidCredentials: return "Неверный логин или пароль"
        case .weakPassword: return "Пароль слишком простой (минимум 8 символов)"
        case .notAuthenticated: return "Требуется вход в аккаунт"
        }
    }
}
