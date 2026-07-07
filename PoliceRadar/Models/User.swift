import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: String
    var username: String
    var markerCount: Int
    var confirmedVoteCount: Int
    var createdAt: Date
    var blockedUserIDs: Set<String>

    var level: UserLevel { UserLevel.level(for: markerCount) }

    /// "Проверенный репортер" получает больший вес голоса при подтверждении меток (см. §7 ТЗ).
    var isVerifiedReporter: Bool {
        markerCount >= 50 && confirmedVoteCount >= 30
    }
}
