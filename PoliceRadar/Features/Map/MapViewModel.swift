import Foundation
import MapKit
import Combine

@MainActor
final class MapViewModel: ObservableObject {
    @Published var markers: [PoliceMarker] = []
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 55.751244, longitude: 37.618423),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @Published var selectedMarker: PoliceMarker?
    @Published var isAddingMarker = false

    private var cancellables = Set<AnyCancellable>()
    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState

        appState.markerService.markersPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] markers in self?.markers = markers }
            .store(in: &cancellables)

        // Центрируем карту на городе пользователя один раз при получении первой геопозиции (см. ТЗ §2).
        appState.locationManager.$currentLocation
            .compactMap { $0 }
            .first()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] coordinate in
                self?.region = MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
            }
            .store(in: &cancellables)
    }

    func vote(on marker: PoliceMarker, stillHere: Bool) {
        Task { try? await appState.markerService.vote(markerID: marker.id, stillHere: stillHere) }
    }

    func report(_ marker: PoliceMarker) {
        Task { try? await appState.markerService.report(markerID: marker.id) }
    }
}
