import Foundation
import CoreLocation
import Combine

/// Реальная реализация — Firestore/Realtime Database listener или Supabase Realtime channel,
/// публикующий изменения без перезагрузки экрана (см. ТЗ §2).
protocol MarkerServiceProtocol {
    var markersPublisher: AnyPublisher<[PoliceMarker], Never> { get }
    func createMarker(type: MarkerType, comment: String, coordinate: CLLocationCoordinate2D, photoData: Data?) async throws
    func vote(markerID: String, stillHere: Bool) async throws
    func report(markerID: String) async throws
    func markers(byAuthor authorID: String) -> [PoliceMarker]
}
