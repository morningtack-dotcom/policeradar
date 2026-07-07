import SwiftUI
import MapKit

struct MapView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: MapViewModel
    @State private var showFilters = false

    init(appState: AppState) {
        _viewModel = StateObject(wrappedValue: MapViewModel(appState: appState))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // TODO: миграция на новый Map(position:) API (iOS 17+) при необходимости кастомных контролов.
                Map(coordinateRegion: $viewModel.region, annotationItems: visibleMarkers) { marker in
                    MapAnnotation(coordinate: marker.coordinate) {
                        MarkerAnnotationView(marker: marker)
                            .onTapGesture { viewModel.selectedMarker = marker }
                    }
                }
                .ignoresSafeArea(edges: .top)

                PoliceCheckerDivider()
                    .frame(maxWidth: .infinity)
            }
            .navigationTitle("Police Radar")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.isAddingMarker = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(PRColor.primaryBlue)
                    }
                }
            }
            .sheet(isPresented: $viewModel.isAddingMarker) {
                AddMarkerView(coordinate: viewModel.region.center)
                    .environmentObject(appState)
            }
            .sheet(item: $viewModel.selectedMarker) { marker in
                MarkerDetailView(marker: marker, viewModel: viewModel)
            }
            .sheet(isPresented: $showFilters) {
                MarkerFilterView()
                    .environmentObject(appState)
            }
        }
    }

    private var visibleMarkers: [PoliceMarker] {
        viewModel.markers.filter { appState.activeMarkerFilters.contains($0.type) }
    }
}
