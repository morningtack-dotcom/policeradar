import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: ChatViewModel

    init(appState: AppState) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(appState: appState))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(viewModel.messages) { message in
                                ChatBubble(
                                    message: message,
                                    isMine: message.authorID == appState.currentUser?.id,
                                    onReport: { viewModel.report(message) }
                                )
                                .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let last = viewModel.messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error).font(.caption).foregroundStyle(PRColor.alertRed).padding(.horizontal)
                }

                PoliceCheckerDivider()

                // Только текстовый ввод — намеренно нет UI для фото/голосовых (см. ТЗ §4).
                HStack {
                    TextField("Сообщение...", text: $viewModel.draft, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        viewModel.send()
                    } label: {
                        Image(systemName: "paperplane.fill")
                    }
                    .disabled(viewModel.draft.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
            }
            .navigationTitle("Общий чат")
        }
    }
}

private struct ChatBubble: View {
    let message: ChatMessage
    let isMine: Bool
    let onReport: () -> Void

    var body: some View {
        VStack(alignment: isMine ? .trailing : .leading, spacing: 2) {
            Text(message.authorUsername)
                .font(.caption2)
                .foregroundStyle(PRColor.textSecondary)
            Text(message.text)
                .padding(10)
                .background(isMine ? PRColor.primaryBlue : Color.white)
                .foregroundStyle(isMine ? .white : PRColor.textPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(PRColor.secondaryBlue.opacity(isMine ? 0 : 0.15))
                )
                .contextMenu {
                    Button(role: .destructive, action: onReport) {
                        Label("Пожаловаться", systemImage: "flag")
                    }
                }
        }
        .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
    }
}
