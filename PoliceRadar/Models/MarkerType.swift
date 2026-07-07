import SwiftUI

enum MarkerType: String, CaseIterable, Codable, Identifiable {
    case stationaryPost
    case movingPatrol
    case speedCamera
    case checkpoint
    case accident

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stationaryPost: return "Стационарный пост"
        case .movingPatrol: return "Патруль в движении"
        case .speedCamera: return "Камера контроля скорости"
        case .checkpoint: return "Проверка документов"
        case .accident: return "ДТП"
        }
    }

    var symbolName: String {
        switch self {
        case .stationaryPost: return "shield.lefthalf.filled"
        case .movingPatrol: return "car.fill"
        case .speedCamera: return "camera.fill"
        case .checkpoint: return "person.fill.checkmark"
        case .accident: return "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .accident: return PRColor.alertRed
        default: return PRColor.secondaryBlue
        }
    }

    /// Базовое время "протухания" метки (полиция перемещается — см. раздел 2 ТЗ).
    var defaultLifetime: TimeInterval {
        switch self {
        case .accident: return 60 * 60
        default: return 45 * 60
        }
    }
}
