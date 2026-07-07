import Foundation
import CoreLocation
import Combine

/// In-memory реализация с автоочисткой протухших меток.
/// Реальная реализация — Firestore/Supabase listener + Cloud Function/Edge Function для протухания и rate-limit.
final class MockMarkerService: MarkerServiceProtocol {
    private let subject = CurrentValueSubject<[PoliceMarker], Never>([])
    private var storage: [PoliceMarker] = []
    private var cleanupTimer: Timer?
    private let currentUserID: () -> String?

    var markersPublisher: AnyPublisher<[PoliceMarker], Never> { subject.eraseToAnyPublisher() }

    init(currentUserID: @escaping () -> String?) {
        self.currentUserID = currentUserID
        cleanupTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.purgeExpired()
        }
    }

    func createMarker(type: MarkerType, comment: String, coordinate: CLLocationCoordinate2D, photoData: Data?) async throws {
        guard let authorID = currentUserID() else { throw AuthError.notAuthenticated }
        guard comment.count <= 50 else { throw ChatError.tooLong }

        var resolvedCoordinate = coordinate
        var createdAt = Date()

        // TODO(prod): перед загрузкой фото в Storage — прогнать через Vision (VNDetectFaceRectanglesRequest /
        // распознавание номерных знаков) и автоматически размыть лица и номера (см. ТЗ §7).
        if let photoData {
            let meta = ExifReader.metadata(from: photoData)
            if let coord = meta.coordinate { resolvedCoordinate = coord }
            if let ts = meta.timestamp { createdAt = ts }
        }

        let marker = PoliceMarker(authorID: authorID, type: type, comment: comment, coordinate: resolvedCoordinate, photoURL: nil, createdAt: createdAt)
        storage.append(marker)
        publish()
    }

    func vote(markerID: String, stillHere: Bool) async throws {
        guard let index = storage.firstIndex(where: { $0.id == markerID }) else { return }
        if stillHere {
            storage[index].stillHereVotes += 1
            storage[index].expiresAt = max(storage[index].expiresAt, Date().addingTimeInterval(15 * 60))
        } else {
            storage[index].goneVotes += 1
        }
        publish()
    }

    func report(markerID: String) async throws {
        guard let index = storage.firstIndex(where: { $0.id == markerID }) else { return }
        storage[index].reportCount += 1
        publish()
    }

    func markers(byAuthor authorID: String) -> [PoliceMarker] {
        storage.filter { $0.authorID == authorID }
    }

    private func purgeExpired() {
        publish()
    }

    private func publish() {
        subject.send(storage.filter { !$0.isExpired })
    }
}
