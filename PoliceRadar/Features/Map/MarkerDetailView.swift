import SwiftUI

struct MarkerDetailView: View {
    let marker: PoliceMarker
    @ObservedObject var viewModel: MapViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    ZStack {
                        Circle().fill(marker.type.color.opacity(0.15)).frame(width: 48, height: 48)
                        Image(systemName: marker.type.symbolName).foregroundStyle(marker.type.color)
                    }
                    VStack(alignment: .leading) {
                        Text(marker.type.title).font(.headline)
                        Text(marker.createdAt, style: .relative).font(.caption).foregroundStyle(PRColor.textSecondary)
                    }
                    Spacer()
                }

                if !marker.comment.isEmpty {
                    Text(marker.comment)
                }

                PoliceCheckerDivider()

                HStack(spacing: 12) {
                    Button {
                        viewModel.vote(on: marker, stillHere: true)
                        dismiss()
                    } label: {
                        Label("Ещё здесь (\(marker.stillHereVotes))", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(PRColor.successGreen)

                    Button {
                        viewModel.vote(on: marker, stillHere: false)
                        dismiss()
                    } label: {
                        Label("Уже уехали (\(marker.goneVotes))", systemImage: "xmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button(role: .destructive) {
                    viewModel.report(marker)
                    dismiss()
                } label: {
                    Label("Пожаловаться", systemImage: "flag")
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Метка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
