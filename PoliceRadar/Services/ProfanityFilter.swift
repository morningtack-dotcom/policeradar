import Foundation

/// MVP-фильтр для чата и комментариев к меткам (см. ТЗ §4, §11.1 — Guideline 1.2 UGC).
/// На проде: вынести на сервер + внешний модерационный сервис (например Perspective API),
/// т.к. клиентский фильтр обходится тривиально и не защищает от накрутки через прямые запросы к API.
enum ProfanityFilter {
    private static let stopWords: Set<String> = [
        "блять", "сука", "хуй", "пизд", "ебан", "мудак", "гандон", "залуп"
    ]

    static func containsProfanity(_ text: String) -> Bool {
        let normalized = text.lowercased()
        return stopWords.contains { normalized.contains($0) }
    }

    static func isSpam(_ text: String, recentMessages: [String]) -> Bool {
        let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return true }
        let repeats = recentMessages.suffix(3).filter { $0 == normalized }.count
        return repeats >= 2
    }
}
