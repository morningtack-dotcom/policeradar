import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: ProfileViewModel
    @State private var showDeleteConfirmation = false

    init(appState: AppState) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(appState: appState))
    }

    var body: some View {
        NavigationStack {
            List {
                if let user = appState.currentUser {
                    Section {
                        HStack(spacing: 16) {
                            LevelBadgeView(level: user.level)
                            VStack(alignment: .leading) {
                                Text(user.username).font(.title3.bold())
                                Text(user.level.title).foregroundStyle(user.level.color)
                                if user.isVerifiedReporter {
                                    Label("Проверенный репортер", systemImage: "checkmark.seal.fill")
                                        .font(.caption)
                                        .foregroundStyle(PRColor.secondaryBlue)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }

                    Section("Мои метки (\(viewModel.myMarkers.count))") {
                        if viewModel.myMarkers.isEmpty {
                            Text("Вы пока не опубликовали ни одной метки").foregroundStyle(PRColor.textSecondary)
                        } else {
                            ForEach(viewModel.myMarkers) { marker in
                                HStack {
                                    Image(systemName: marker.type.symbolName).foregroundStyle(marker.type.color)
                                    VStack(alignment: .leading) {
                                        Text(marker.type.title)
                                        Text(marker.createdAt, style: .date).font(.caption).foregroundStyle(PRColor.textSecondary)
                                    }
                                }
                            }
                        }
                    }

                    Section {
                        Button("Выйти из аккаунта") { appState.logout() }
                        Button("Удалить аккаунт", role: .destructive) { showDeleteConfirmation = true }
                    }
                }
            }
            .navigationTitle("Профиль")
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
            .onAppear { viewModel.refresh() }
        }
    }
}
