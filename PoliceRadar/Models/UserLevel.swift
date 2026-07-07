import SwiftUI

enum UserLevel: Int, CaseIterable {
    case level1 = 1, level2, level3, level4, level5

    static func level(for markerCount: Int) -> UserLevel {
        switch markerCount {
        case 150...: return .level5
        case 100..<150: return .level4
        case 50..<100: return .level3
        case 10..<50: return .level2
        default: return .level1
        }
    }

    var title: String { "Уровень \(rawValue)" }

    var threshold: Int {
        switch self {
        case .level1: return 0
        case .level2: return 10
        case .level3: return 50
        case .level4: return 100
        case .level5: return 150
        }
    }

    /// SF Symbols-заглушки. На проде — заменить кастомным SVG-набором щитов (см. дизайн-гайд §10).
    var symbolName: String {
        switch self {
        case .level1: return "shield"
        case .level2: return "shield.fill"
        case .level3: return "shield.righthalf.filled"
        case .level4: return "shield.lefthalf.filled"
        case .level5: return "shield.checkerboard"
        }
    }

    var color: Color {
        switch self {
        case .level1: return PRColor.levelGray
        case .level2: return PRColor.levelGreen
        case .level3: return PRColor.levelBlue
        case .level4: return PRColor.levelPurple
        case .level5: return PRColor.levelGold
        }
    }
}
