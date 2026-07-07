import SwiftUI

struct MarkerFilterView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(MarkerType.allCases) { type in
                Button {
                    toggle(type)
                } label: {
                    HStack {
                        Label(type.title, systemImage: type.symbolName)
                        Spacer()
                        if appState.activeMarkerFilters.contains(type) {
                            Image(systemName: "checkmark").foregroundStyle(PRColor.primaryBlue)
                        }
                    }
                }
                .foregroundStyle(PRColor.textPrimary)
            }
            .navigationTitle("Фильтры меток")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }

    private func toggle(_ type: MarkerType) {
        if appState.activeMarkerFilters.contains(type) {
            appState.activeMarkerFilters.remove(type)
        } else {
            appState.activeMarkerFilters.insert(type)
        }
    }
}
