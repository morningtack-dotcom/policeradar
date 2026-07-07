import SwiftUI
import PhotosUI
import CoreLocation

struct AddMarkerView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let coordinate: CLLocationCoordinate2D

    @State private var selectedType: MarkerType = .stationaryPost
    @State private var comment = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var errorMessage: String?
    @State private var isSubmitting = false

    private let commentLimit = 50

    var body: some View {
        NavigationStack {
            Form {
                Section("Тип метки") {
                    Picker("Тип", selection: $selectedType) {
                        ForEach(MarkerType.allCases) { type in
                            Label(type.title, systemImage: type.symbolName).tag(type)
                        }
                    }
                    .pickerStyle(.inline)
                }

                Section("Комментарий") {
                    TextField("Например: пост у моста", text: $comment)
                        .onChange(of: comment) { _, newValue in
                            if newValue.count > commentLimit {
                                comment = String(newValue.prefix(commentLimit))
                            }
                        }
                    Text("\(comment.count)/\(commentLimit)")
                        .font(.caption)
                        .foregroundStyle(PRColor.textSecondary)
                }

                Section("Фото (опционально)") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(photoData == nil ? "Добавить фото" : "Фото прикреплено", systemImage: "camera")
                    }
                    .onChange(of: selectedPhoto) { _, item in
                        Task {
                            photoData = try? await item?.loadTransferable(type: Data.self)
                        }
                    }
                    Text("Если в фото есть геометки и время съёмки, место и время метки будут взяты из них автоматически.")
                        .font(.caption)
                        .foregroundStyle(PRColor.textSecondary)
                }

                if let errorMessage {
                    Text(errorMessage).foregroundStyle(PRColor.alertRed)
                }
            }
            .navigationTitle("Новая метка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSubmitting ? "..." : "Опубликовать") {
                        Task { await submit() }
                    }
                    .disabled(comment.isEmpty || isSubmitting)
                }
            }
        }
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            try await appState.markerService.createMarker(
                type: selectedType,
                comment: comment,
                coordinate: coordinate,
                photoData: photoData
            )
            appState.incrementMarkerCount()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
