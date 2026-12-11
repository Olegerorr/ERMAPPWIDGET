import Foundation

struct WeatherSnapshot {
    let temperature: Int
    let description: String
    let symbol: String
}

enum WeatherClient {
    static func fetch(city: String) async throws -> WeatherSnapshot {
        var geo = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        geo.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        let (geoData, _) = try await URLSession.shared.data(from: geo.url!)
        let place = try JSONDecoder().decode(GeocodingResponse.self, from: geoData)
        guard let result = place.results?.first else { throw WeatherError.cityNotFound }

        var forecast = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        forecast.queryItems = [
            URLQueryItem(name: "latitude", value: "\(result.latitude)"),
            URLQueryItem(name: "longitude", value: "\(result.longitude)"),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        let (data, _) = try await URLSession.shared.data(from: forecast.url!)
        let response = try JSONDecoder().decode(ForecastResponse.self, from: data)
        let code = response.current.weatherCode
        return WeatherSnapshot(
            temperature: Int(response.current.temperature.rounded()),
            description: description(for: code),
            symbol: symbol(for: code)
        )
    }

    static func description(for code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1, 2: return "Partly cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Fog"
        case 51, 53, 55, 56, 57: return "Drizzle"
        case 61, 63, 65, 66, 67: return "Rain"
        case 71, 73, 75, 77: return "Snow"
        case 80, 81, 82: return "Showers"
        case 85, 86: return "Snow showers"
        case 95, 96, 99: return "Thunderstorm"
        default: return "Weather"
        }
    }

    static func symbol(for code: Int) -> String {
        switch code {
        case 0: return "sun.max.fill"
        case 1, 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 56, 57: return "cloud.drizzle.fill"
        case 61, 63, 65, 66, 67, 80, 81, 82: return "cloud.rain.fill"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }

    private struct GeocodingResponse: Decodable {
        let results: [Place]?
        struct Place: Decodable {
            let latitude: Double
            let longitude: Double
        }
    }

    private struct ForecastResponse: Decodable {
        let current: Current
        struct Current: Decodable {
            let temperature: Double
            let weatherCode: Int
            enum CodingKeys: String, CodingKey {
                case temperature = "temperature_2m"
                case weatherCode = "weather_code"
            }
        }
    }

    enum WeatherError: LocalizedError {
        case cityNotFound
        var errorDescription: String? { "Couldn't find that city. Check the spelling and try again." }
    }
}
