import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Уведомления") {
                    VStack(alignment: .leading) {
                        Text("Радиус уведомлений: \(Int(appState.notificationRadiusKm)) км")
                        Slider(value: $appState.notificationRadiusKm, in: 1...20, step: 1)
                            .tint(PRColor.primaryBlue)
                    }
                }

                Section("Фильтры карты") {
                    ForEach(MarkerType.allCases) { type in
                        Toggle(isOn: Binding(
                            get: { appState.activeMarkerFilters.contains(type) },
                            set: { isOn in
                                if isOn { appState.activeMarkerFilters.insert(type) }
                                else { appState.activeMarkerFilters.remove(type) }
                            }
                        )) {
                            Label(type.title, systemImage: type.symbolName)
                        }
                    }
                    .tint(PRColor.primaryBlue)
                }

                Section("Аккаунт") {
                    Button("Выйти из аккаунта") { appState.logout() }
                    Button("Удалить аккаунт", role: .destructive) { showDeleteConfirmation = true }
                }

                Section("Правовая информация") {
                    Link("Условия использования", destination: URL(string: "https://example.com/terms")!)
                    Link("Политика конфиденциальности", destination: URL(string: "https://example.com/privacy")!)
                    Link("Написать в поддержку", destination: URL(string: "mailto:support@example.com")!)
                }
            }
            .navigationTitle("Настройки")
            .confirmationDialog(
                "Удалить аккаунт и все данные без возможности восстановления?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Удалить", role: .destructive) {
                    Task { try? await appState.deleteAccount() }
                }
                Button("Отмена", role: .cancel) {}
            }
        }
    }
}
