import Foundation
import SwiftUI

enum WidgetContentType: String, CaseIterable, Codable, Identifiable {
    case clock = "Clock"
    case date = "Date"
    case text = "Text"
    case calendar = "Calendar"
    case weather = "Weather"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .clock: return "clock"
        case .date: return "calendar"
        case .text: return "text.alignleft"
        case .calendar: return "calendar.badge.clock"
        case .weather: return "cloud.sun"
        }
    }
}

enum WidgetBackgroundStyle: String, CaseIterable, Codable, Identifiable {
    case gradient = "Gradient"
    case solid = "Solid"
    case photo = "Photo"
    case glass = "Glass"

    var id: String { rawValue }
}

enum WidgetSizeChoice: String, CaseIterable, Codable, Identifiable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"

    var id: String { rawValue }
}

struct WidgetConfig: Codable, Equatable {
    var title: String = "My Widget"
    var subtitle: String = "Made with Erm Ztudio"
    var contentType: WidgetContentType = .clock
    var backgroundStyle: WidgetBackgroundStyle = .gradient
    var size: WidgetSizeChoice = .medium
    var accentHex: String = "#B7A2FF"
    var secondaryHex: String = "#25203B"
    var textHex: String = "#FFFFFF"
    var fontSize: Double = 24
    var city: String = "Chișinău"
    var photoFileName: String = "widget-background.jpg"
    var showTitle: Bool = true
    var showSubtitle: Bool = true

    static let `default` = WidgetConfig()

    var accentColor: Color { Color(hex: accentHex) }
    var secondaryColor: Color { Color(hex: secondaryHex) }
    var textColor: Color { Color(hex: textHex) }

    func encodedShareCode() throws -> String {
        let data = try JSONEncoder().encode(self)
        return "ERMZ1-" + data.base64URLEncodedString()
    }

    static func decodeShareCode(_ code: String) throws -> WidgetConfig {
        let cleaned = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let payload = cleaned.hasPrefix("ERMZ1-") ? String(cleaned.dropFirst(6)) : cleaned
        guard let data = Data(base64URLString: payload) else {
            throw ShareCodeError.invalid
        }
        return try JSONDecoder().decode(WidgetConfig.self, from: data)
    }
}

enum ShareCodeError: LocalizedError {
    case invalid
    var errorDescription: String? { "That code is not valid. Copy the complete ERMZ1 code and try again." }
}

extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    init?(base64URLString: String) {
        var value = base64URLString
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = value.count % 4
        if remainder > 0 { value += String(repeating: "=", count: 4 - remainder) }
        self.init(base64Encoded: value)
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b, a: Double
        switch cleaned.count {
        case 8:
            r = Double((value >> 24) & 0xff) / 255
            g = Double((value >> 16) & 0xff) / 255
            b = Double((value >> 8) & 0xff) / 255
            a = Double(value & 0xff) / 255
        default:
            r = Double((value >> 16) & 0xff) / 255
            g = Double((value >> 8) & 0xff) / 255
            b = Double(value & 0xff) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
