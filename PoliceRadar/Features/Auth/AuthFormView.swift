import SwiftUI

struct AuthFormView: View {
    enum Mode { case login, register }
    let mode: Mode

    @EnvironmentObject var appState: AppState
    @State private var username = ""
    @State private var password = ""
    @State private var agreedToTerms = false
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 16) {
            TextField("Имя пользователя", text: $username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Пароль (минимум 8 символов)", text: $password)
                .textFieldStyle(.roundedBorder)

            if mode == .register {
                Toggle(isOn: $agreedToTerms) {
                    Text("Я принимаю условия использования и политику конфиденциальности")
                        .font(.footnote)
                }
                .tint(PRColor.primaryBlue)
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(PRColor.alertRed)
            }

            Button {
                Task { await submit() }
            } label: {
                Group {
                    if isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text(mode == .login ? "Войти" : "Создать аккаунт")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .background(PRColor.primaryBlue)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isLoading || username.isEmpty || password.isEmpty)

            Spacer()
        }
        .padding()
    }

    private func submit() async {
        errorMessage = nil
        if mode == .register && !agreedToTerms {
            errorMessage = "Необходимо принять условия использования"
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let user = mode == .login
                ? try await appState.authService.login(username: username, password: password)
                : try await appState.authService.register(username: username, password: password)
            appState.currentUser = user
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
