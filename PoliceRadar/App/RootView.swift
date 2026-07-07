import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if appState.isRestoringSession {
                ProgressView()
            } else if !appState.hasCompletedOnboarding {
                OnboardingView()
            } else if appState.currentUser == nil {
                AuthContainerView()
            } else {
                MainTabView(appState: appState)
            }
        }
        .animation(.default, value: appState.hasCompletedOnboarding)
        .animation(.default, value: appState.currentUser)
    }
}
