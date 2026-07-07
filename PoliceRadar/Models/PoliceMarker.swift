import Foundation
import CoreLocation

struct PoliceMarker: Identifiable, Codable, Equatable {
    let id: String
    let authorID: String
    var type: MarkerType
    var comment: String
    var latitude: Double
    var longitude: Double
    var photoURL: String?
    let createdAt: Date
    var expiresAt: Date
    var stillHereVotes: Int
    var goneVotes: Int
    var reportCount: Int

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Метка протухает по времени, либо когда голоса "уже уехали" явно перевешивают.
    var isExpired: Bool {
        Date() >= expiresAt || goneVotes - stillHereVotes >= 3
    }

    init(id: String = UUID().uuidString,
         authorID: String,
         type: MarkerType,
         comment: String,
         coordinate: CLLocationCoordinate2D,
         photoURL: String? = nil,
         createdAt: Date = Date(),
         weightedLifetime: TimeInterval? = nil) {
        self.id = id
        self.authorID = authorID
        self.type = type
        self.comment = comment
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.photoURL = photoURL
        self.createdAt = createdAt
        self.expiresAt = createdAt.addingTimeInterval(weightedLifetime ?? type.defaultLifetime)
        self.stillHereVotes = 0
        self.goneVotes = 0
        self.reportCount = 0
    }
}
