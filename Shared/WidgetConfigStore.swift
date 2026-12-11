import Foundation
import WidgetKit

enum WidgetConfigStore {
    static let appGroupID = "group.com.ermztudio.widget"
    static let configFileName = "widget-config.json"
    static let photoFileName = "widget-background.jpg"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }

    static var configURL: URL? {
        containerURL?.appendingPathComponent(configFileName)
    }

    static var photoURL: URL? {
        containerURL?.appendingPathComponent(photoFileName)
    }

    static func load() -> WidgetConfig {
        guard let url = configURL,
              let data = try? Data(contentsOf: url),
              let config = try? JSONDecoder().decode(WidgetConfig.self, from: data) else {
            return .default
        }
        return config
    }

    static func save(_ config: WidgetConfig) throws {
        guard let url = configURL else {
            throw StoreError.appGroupUnavailable
        }
        let data = try JSONEncoder().encode(config)
        try data.write(to: url, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func savePhoto(_ data: Data) throws {
        guard let url = photoURL else { throw StoreError.appGroupUnavailable }
        try data.write(to: url, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    enum StoreError: LocalizedError {
        case appGroupUnavailable
        var errorDescription: String? {
            "The App Group container is unavailable. Check Signing & Capabilities for both targets."
        }
    }
}
