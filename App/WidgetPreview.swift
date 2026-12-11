import SwiftUI

struct WidgetPreview: View {
    let config: WidgetConfig
    let weatherLine: String

    var body: some View {
        ZStack {
            WidgetBackground(config: config)
            WidgetContentView(config: config, weatherLine: weatherLine, date: Date(), isPreview: true)
                .padding(16)
        }
        .frame(height: previewHeight)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(0.15), lineWidth: 1))
        .shadow(color: config.accentColor.opacity(0.18), radius: 20, y: 8)
        .overlay(alignment: .topLeading) {
            Text("PREVIEW")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(1.5)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(.black.opacity(0.25), in: Capsule())
                .padding(12)
        }
    }

    private var previewHeight: CGFloat {
        switch config.size {
        case .small: return 180
        case .medium: return 190
        case .large: return 300
        }
    }
}
