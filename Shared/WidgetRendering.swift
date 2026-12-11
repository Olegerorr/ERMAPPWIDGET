import SwiftUI
import WidgetKit

struct WidgetBackground: View {
    let config: WidgetConfig

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                switch config.backgroundStyle {
                case .gradient:
                    LinearGradient(
                        colors: [config.accentColor.opacity(0.95), config.secondaryColor, Color.black],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                case .solid:
                    config.secondaryColor
                case .glass:
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), config.secondaryColor.opacity(0.72), Color.black.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Circle()
                        .fill(config.accentColor.opacity(0.25))
                        .frame(width: proxy.size.width * 0.8)
                        .blur(radius: 24)
                        .offset(x: proxy.size.width * 0.35, y: -proxy.size.height * 0.25)
                case .photo:
                    if let url = WidgetConfigStore.photoURL,
                       let uiImage = UIImage(contentsOfFile: url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .clipped()
                        LinearGradient(colors: [.black.opacity(0.05), .black.opacity(0.68)], startPoint: .top, endPoint: .bottom)
                    } else {
                        LinearGradient(colors: [config.accentColor, config.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

struct WidgetContentView: View {
    let config: WidgetConfig
    let weatherLine: String
    let date: Date
    var isPreview: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if config.showTitle {
                Text(config.title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(config.textColor.opacity(0.82))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            mainContent
            Spacer(minLength: 0)
            if config.showSubtitle && config.contentType != .text {
                Text(config.subtitle)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(config.textColor.opacity(0.72))
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .foregroundStyle(config.textColor)
    }

    @ViewBuilder
    private var mainContent: some View {
        switch config.contentType {
        case .clock:
            VStack(alignment: .leading, spacing: 2) {
                Text(date, format: .dateTime.hour().minute())
                    .font(.system(size: config.fontSize, weight: .bold, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.55)
                    .lineLimit(1)
                Text(date, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(config.textColor.opacity(0.75))
            }
        case .date:
            VStack(alignment: .leading, spacing: 0) {
                Text(date, format: .dateTime.day())
                    .font(.system(size: config.fontSize + 12, weight: .bold, design: .rounded))
                Text(date, format: .dateTime.weekday(.wide).month(.wide))
                    .font(.system(size: 14, weight: .medium, design: .rounded))
            }
        case .text:
            Text(config.subtitle.isEmpty ? config.title : config.subtitle)
                .font(.system(size: config.fontSize, weight: .bold, design: .rounded))
                .lineLimit(4)
                .minimumScaleFactor(0.5)
        case .calendar:
            VStack(alignment: .leading, spacing: 5) {
                Text(date, format: .dateTime.month(.wide).year())
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                HStack(spacing: 5) {
                    ForEach(["M", "T", "W", "T", "F", "S", "S"].indices, id: \.self) { index in
                        Text(["M", "T", "W", "T", "F", "S", "S"][index])
                            .font(.system(size: 9, weight: .bold))
                            .frame(maxWidth: .infinity)
                    }
                }
                HStack(spacing: 5) {
                    ForEach(calendarDayNumbers, id: \.self) { day in
                        Text(day == Calendar.current.component(.day, from: date) ? "●" : "\(day)")
                            .font(.system(size: 11, weight: day == Calendar.current.component(.day, from: date) ? .bold : .regular))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        case .weather:
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: weatherSymbol)
                    .font(.system(size: config.fontSize + 2))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(config.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(weatherLine)
                        .font(.system(size: config.fontSize * 0.65, weight: .bold, design: .rounded))
                        .lineLimit(2)
                        .minimumScaleFactor(0.55)
                    Text(config.city)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(config.textColor.opacity(0.7))
                }
            }
        }
    }

    private var weatherSymbol: String {
        let lower = weatherLine.lowercased()
        if lower.contains("rain") { return "cloud.rain.fill" }
        if lower.contains("snow") { return "cloud.snow.fill" }
        if lower.contains("clear") || lower.contains("sun") { return "sun.max.fill" }
        return "cloud.sun.fill"
    }

    private var calendarDayNumbers: [Int] {
        let calendar = Calendar.current
        let day = calendar.component(.day, from: date)
        let range = calendar.range(of: .day, in: .month, for: date) ?? 1..<29
        let start = max(1, min(day - 3, range.count - 6))
        return Array(start...min(range.count, start + 6))
    }
}

import UIKit
