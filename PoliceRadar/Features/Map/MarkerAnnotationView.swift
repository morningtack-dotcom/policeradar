import SwiftUI

struct MarkerAnnotationView: View {
    let marker: PoliceMarker

    var body: some View {
        ZStack {
            Circle()
                .fill(marker.type.color)
                .frame(width: 34, height: 34)
                .shadow(radius: 2)

            Image(systemName: marker.type.symbolName)
                .foregroundStyle(.white)
                .font(.system(size: 15, weight: .bold))
        }
        .overlay(alignment: .topTrailing) {
            if isFresh {
                Circle()
                    .fill(PRColor.alertRed)
                    .frame(width: 10, height: 10)
                    .modifier(PulseEffect())
            }
        }
    }

    private var isFresh: Bool {
        Date().timeIntervalSince(marker.createdAt) < 5 * 60
    }
}
