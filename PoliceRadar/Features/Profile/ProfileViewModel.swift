import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var myMarkers: [PoliceMarker] = []
    private let appState: AppState
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        appState.markerService.markersPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refresh() }
            .store(in: &cancellables)
    }

    func refresh() {
        guard let userID = appState.currentUser?.id else { return }
        myMarkers = appState.markerService.markers(byAuthor: userID)
    }
}
