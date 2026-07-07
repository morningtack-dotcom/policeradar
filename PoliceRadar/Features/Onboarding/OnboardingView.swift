import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(PRColor.primaryBlue)

            Text("Police Radar")
                .font(.system(.largeTitle, design: .default, weight: .bold))
                .foregroundStyle(PRColor.textPrimary)

            Text("Сервис безопасности дорожного движения: сообщество водителей делится метками о ситуации на дороге в реальном времени.")
                .multilineTextAlignment(.center)
                .foregroundStyle(PRColor.textSecondary)
                .padding(.horizontal, 32)

            PoliceCheckerDivider()
                .padding(.horizontal, 40)

            VStack(alignment: .leading, spacing: 12) {
                Label("Нужен доступ к геолокации, чтобы показывать метки рядом с вами и центрировать карту на вашем городе.", systemImage: "location.fill.viewfinder")
                Label("Мы не запрашиваем доступ \"Всегда\" без необходимости.", systemImage: "lock.shield")
            }
            .font(.footnote)
            .foregroundStyle(PRColor.textSecondary)
            .padding(.horizontal, 32)

            Spacer()

            Button {
                appState.locationManager.requestPermission()
                appState.completeOnboarding()
            } label: {
                Text("Разрешить геолокацию и продолжить")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(PRColor.primaryBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(PRColor.backgroundLight.ignoresSafeArea())
    }
}
