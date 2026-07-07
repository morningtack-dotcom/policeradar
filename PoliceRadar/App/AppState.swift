import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var currentUser: User?
    @Published var isRestoringSession = true
    @Published var hasCompletedOnboarding: Bool
    @Published var notificationRadiusKm: Double = 5
    @Published var activeMarkerFilters: Set<MarkerType> = Set(MarkerType.allCases)

    let locationManager = LocationManager()
    let authService: MockAuthService
    lazy var markerService: MockMarkerService = MockMarkerService(currentUserID: { [weak self] in self?.currentUser?.id })
    lazy var chatService: MockChatService = MockChatService(currentUser: { [weak self] in self?.currentUser })

    private static let onboardingKey = "com.policeradar.onboardingComplete"

    init() {
        self.authService = MockAuthService()
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Self.onboardingKey)
        Task { await restoreSession() }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: Self.onboardingKey)
    }

    func restoreSession() async {
        currentUser = await authService.restoreSession()
        isRestoringSession = false
    }

    func logout() {
        authService.logout()
        currentUser = nil
    }

    func deleteAccount() async throws {
        try await authService.deleteAccount()
        currentUser = nil
    }

    /// Вызывается после успешной публикации метки — увеличивает счётчик уровня пользователя.
    func incrementMarkerCount() {
        guard var user = currentUser else { return }
        user.markerCount += 1
        currentUser = user
        authService.updateStoredUser(user)
    }
}
