import SwiftUI

struct MainTabView: View {
    let appState: AppState

    var body: some View {
        TabView {
            MapView(appState: appState)
                .tabItem { Label("Карта", systemImage: "map.fill") }

            ChatView(appState: appState)
                .tabItem { Label("Чат", systemImage: "bubble.left.and.bubble.right.fill") }

            ProfileView(appState: appState)
                .tabItem { Label("Профиль", systemImage: "person.crop.circle.fill") }

            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
        }
        .tint(PRColor.primaryBlue)
    }
}
