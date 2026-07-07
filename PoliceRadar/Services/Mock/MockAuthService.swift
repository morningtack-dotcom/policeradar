import Foundation
import CryptoKit

/// In-memory реализация для разработки/демо без бэкенда.
/// ВАЖНО: SHA256 здесь — только для мока. На реальном сервере пароль обязан хэшироваться
/// bcrypt/argon2 и никогда не покидать сервер в открытом виде (см. ТЗ §1, §5).
final class MockAuthService: AuthServiceProtocol {
    private struct StoredAccount {
        var user: User
        let passwordHash: String
    }

    private var accounts: [String: StoredAccount] = [:]
    private let sessionKey = "com.policeradar.sessionToken"

    func register(username: String, password: String) async throws -> User {
        let normalized = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard !normalized.isEmpty else { throw AuthError.invalidCredentials }
        guard accounts[normalized] == nil else { throw AuthError.usernameTaken }
        guard password.count >= 8 else { throw AuthError.weakPassword }

        let user = User(id: UUID().uuidString, username: username, markerCount: 0, confirmedVoteCount: 0, createdAt: Date(), blockedUserIDs: [])
        accounts[normalized] = StoredAccount(user: user, passwordHash: Self.hash(password))
        issueSession(for: user)
        return user
    }

    func login(username: String, password: String) async throws -> User {
        let normalized = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard let account = accounts[normalized], account.passwordHash == Self.hash(password) else {
            throw AuthError.invalidCredentials
        }
        issueSession(for: account.user)
        return account.user
    }

    func restoreSession() async -> User? {
        guard let token = KeychainHelper.read(forKey: sessionKey),
              let userID = token.split(separator: ":").first.map(String.init) else { return nil }
        return accounts.values.first { $0.user.id == userID }?.user
    }

    /// Позволяет синхронизировать локально изменённого пользователя (например markerCount) обратно в мок-хранилище.
    func updateStoredUser(_ user: User) {
        let key = accounts.first(where: { $0.value.user.id == user.id })?.key
        guard let key else { return }
        accounts[key]?.user = user
    }

    func logout() {
        KeychainHelper.delete(forKey: sessionKey)
    }

    func deleteAccount() async throws {
        guard let token = KeychainHelper.read(forKey: sessionKey),
              let userID = token.split(separator: ":").first.map(String.init) else {
            throw AuthError.notAuthenticated
        }
        accounts = accounts.filter { $0.value.user.id != userID }
        logout()
    }

    private func issueSession(for user: User) {
        let token = "\(user.id):\(UUID().uuidString)"
        KeychainHelper.save(token, forKey: sessionKey)
    }

    private static func hash(_ value: String) -> String {
        let digest = SHA256.hash(data: Data(value.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
