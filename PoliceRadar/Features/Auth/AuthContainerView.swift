import SwiftUI

struct AuthContainerView: View {
    @State private var isRegistering = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $isRegistering) {
                    Text("Вход").tag(false)
                    Text("Регистрация").tag(true)
                }
                .pickerStyle(.segmented)
                .padding()

                AuthFormView(mode: isRegistering ? .register : .login)
                    .id(isRegistering) // сброс полей формы при переключении вкладки
            }
            .background(PRColor.backgroundLight.ignoresSafeArea())
            .navigationTitle("Police Radar")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
