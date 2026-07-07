import Foundation

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: String
    let authorID: String
    let authorUsername: String
    var text: String
    let createdAt: Date
    var reportCount: Int

    init(id: String = UUID().uuidString,
         authorID: String,
         authorUsername: String,
         text: String,
         createdAt: Date = Date(),
         reportCount: Int = 0) {
        self.id = id
        self.authorID = authorID
        self.authorUsername = authorUsername
        self.text = text
        self.createdAt = createdAt
        self.reportCount = reportCount
    }
}
