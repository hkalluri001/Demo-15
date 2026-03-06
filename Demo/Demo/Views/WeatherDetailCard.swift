import SwiftUI

/// Displays detailed weather information in a premium glassmorphism card layout.
/// Shows city name, country, weather description, temperature, feels-like,
/// humidity, wind speed, and pressure with staggered fade-in animations.
struct WeatherDetailCard: View {

    /// The weather response data to display.
    let weather: WeatherResponse

    @State private var appearStage = 0

    var body: some View {
        VStack(spacing: 14) {
            // City name and country code header
            HStack(spacing: 6) {
                Text(weather.name)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                if let country = weather.sys.country {
                    Text(country)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .opacity(appearStage >= 1 ? 1 : 0)
            .offset(y: appearStage >= 1 ? 0 : 10)

            // Weather condition description
            if let condition = weather.weather.first {
                Text(condition.description.capitalized)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.7))
                    .opacity(appearStage >= 2 ? 1 : 0)
                    .offset(y: appearStage >= 2 ? 0 : 10)
            }

            // Temperature display
            VStack(spacing: 4) {
                Text(String(format: NSLocalizedString("temperature_format", comment: ""), Int(weather.main.temp.kelvinToFahrenheit)))
                    .font(.system(size: 64, weight: .ultraLight, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .white.opacity(0.3), radius: 8)

                Text(String(format: NSLocalizedString("feels_like_format", comment: ""), Int(weather.main.feelsLike.kelvinToFahrenheit)))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .opacity(appearStage >= 3 ? 1 : 0)
            .offset(y: appearStage >= 3 ? 0 : 10)

            // Detail stats grid with SF Symbol icons
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                detailItem(icon: "humidity.fill", title: NSLocalizedString("humidity_label", comment: ""), value: String(format: NSLocalizedString("humidity_format", comment: ""), weather.main.humidity))
                detailItem(icon: "wind", title: NSLocalizedString("wind_label", comment: ""), value: String(format: NSLocalizedString("wind_format", comment: ""), weather.wind.speed))
                detailItem(icon: "barometer", title: NSLocalizedString("pressure_label", comment: ""), value: String(format: NSLocalizedString("pressure_format", comment: ""), weather.main.pressure))
                detailItem(icon: "thermometer.medium", title: NSLocalizedString("feels_like_label", comment: ""), value: String(format: NSLocalizedString("temperature_format", comment: ""), Int(weather.main.feelsLike.kelvinToFahrenheit)))
            }
            .opacity(appearStage >= 4 ? 1 : 0)
            .offset(y: appearStage >= 4 ? 0 : 10)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 16, y: 8)
        .onAppear {
            for stage in 1...4 {
                withAnimation(.easeOut(duration: 0.35).delay(Double(stage) * 0.15)) {
                    appearStage = stage
                }
            }
        }
    }

    /// Creates a single detail item view with an SF Symbol icon, title label, and value.
    private func detailItem(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(.white.opacity(0.1))
                )

            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.05))
        )
    }
}
