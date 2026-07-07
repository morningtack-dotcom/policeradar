import SwiftUI

struct LevelBadgeView: View {
    let level: UserLevel

    var body: some View {
        ZStack {
            Circle()
                .fill(level.color.opacity(0.15))
                .frame(width: 64, height: 64)
            Image(systemName: level.symbolName)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(level.color)
        }
    }
}
