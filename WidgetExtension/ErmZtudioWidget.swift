import WidgetKit
import SwiftUI

struct ErmWidgetEntry: TimelineEntry {
    let date: Date
    let config: WidgetConfig
    let weatherLine: String
}

struct ErmWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> ErmWidgetEntry {
        ErmWidgetEntry(date: Date(), config: .default, weatherLine: "18° · Partly cloudy")
    }

    func getSnapshot(in context: Context, completion: @escaping (ErmWidgetEntry) -> Void) {
        completion(ErmWidgetEntry(date: Date(), config: WidgetConfigStore.load(), weatherLine: "18° · Partly cloudy"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ErmWidgetEntry>) -> Void) {
        let config = WidgetConfigStore.load()
        Task {
            var weather = "Open app to refresh"
            if config.contentType == .weather {
                do {
                    let result = try await WeatherClient.fetch(city: config.city)
                    weather = "\(result.temperature)° · \(result.description)"
                } catch {
                    weather = "Weather unavailable"
                }
            }
            let entry = ErmWidgetEntry(date: Date(), config: config, weatherLine: weather)
            let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }
}

struct ErmZtudioWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: ErmWidgetProvider.Entry

    var body: some View {
        ZStack {
            WidgetBackground(config: entry.config)
            WidgetContentView(config: entry.config, weatherLine: entry.weatherLine, date: entry.date)
                .padding(widgetPadding)
        }
        .containerBackground(.clear, for: .widget)
    }

    private var widgetPadding: CGFloat {
        switch family {
        case .systemSmall: return 12
        case .systemLarge: return 16
        default: return 14
        }
    }
}

struct ErmZtudioWidget: Widget {
    let kind = "ErmZtudioWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ErmWidgetProvider()) { entry in
            ErmZtudioWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Erm Ztudio Widget")
        .description("Your own customizable clock, date, text, calendar, or weather widget.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct ErmZtudioWidgetBundle: WidgetBundle {
    var body: some Widget {
        ErmZtudioWidget()
    }
}
