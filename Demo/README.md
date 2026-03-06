# WeatherApp

A native iOS weather application built with **SwiftUI + UIKit Coordinator pattern**, featuring city search, GPS-based weather, voice search, two-tier image caching, and full localization — all with **zero third-party dependencies**.

## Project Overview

WeatherApp fetches real-time weather data from the [OpenWeatherMap API](https://openweathermap.org/api) and displays temperature, humidity, wind speed, pressure, and weather conditions with dynamic gradient backgrounds that adapt to the current weather and time of day.

The app follows a **Coordinator + MVVM** architecture with **protocol-oriented dependency injection**, making every service mockable and testable.

### Screenshots

| Search | Weather Display | Landscape |
|--------|----------------|-----------|
| City text search with glassmorphism UI | Animated weather card with icon | Responsive side-by-side layout |

## Features

- **City Search** — Type a city name to fetch current weather
- **GPS Weather** — Auto-fetches weather for your current location on launch
- **Voice Search** — Tap the microphone button to speak a city name (Speech framework)
- **Dynamic Backgrounds** — Gradient changes based on weather condition (Clear, Clouds, Rain, Snow) and day/night
- **Weather Icons** — Cached condition icons from OpenWeatherMap with two-tier caching
- **Responsive Layout** — Adapts between portrait (vertical stack) and landscape (side-by-side) using GeometryReader
- **Localization** — English and Spanish (UI, errors, and permission descriptions)
- **City Persistence** — Last searched city saved to UserDefaults and restored on next launch
- **Animated UI** — Pulsing cloud loader, staggered card animations, glassmorphism search bar
- **Error Alerts** — User-friendly localized error messages for all failure scenarios

## Architecture

```
┌─────────────────────────────────────────────────┐
│                   AppDelegate                    │
│                   SceneDelegate                  │
└──────────────────────┬──────────────────────────┘
                       │
              ┌────────▼────────┐
              │  AppCoordinator  │
              └────────┬────────┘
                       │
            ┌──────────▼──────────┐
            │  WeatherCoordinator  │──── DependencyContainer
            └──────────┬──────────┘          │
                       │            ┌────────┴────────────┐
            ┌──────────▼──────────┐ │  Services (Protocols)│
            │  WeatherViewModel    │◄┤  - NetworkService    │
            │  (@MainActor)        │ │  - WeatherAPIService │
            └──────────┬──────────┘ │  - ImageCacheService │
                       │            │  - LocationService   │
            ┌──────────▼──────────┐ │  - SpeechRecognition │
            │  SwiftUI Views       │ │  - CityPersistence   │
            │  (UIHostingController│ └─────────────────────┘
            └─────────────────────┘
```

### Pattern Summary

| Pattern | Usage |
|---------|-------|
| **Coordinator** | Manages navigation flow; bridges UIKit `UINavigationController` with SwiftUI views via `UIHostingController` |
| **MVVM** | `WeatherViewModel` holds `@Published` state consumed by SwiftUI views via `@ObservedObject` |
| **Protocol-Oriented DI** | Every service defined as a protocol (`*Protocol`) with a concrete implementation (`*Impl`). `DependencyContainer` provides lazy-initialized instances |
| **Async/Await** | All network, location, and speech operations use structured concurrency — no completion handlers |
| **AsyncStream** | Speech recognition streams partial transcription results in real-time |

### Project Structure

```
Demo/
├── App/                    # AppDelegate, SceneDelegate (UIKit lifecycle)
├── Coordinators/           # Coordinator protocol, AppCoordinator, WeatherCoordinator
├── DI/                     # DependencyContainerProtocol, DependencyContainer
├── Models/                 # WeatherResponse, WeatherError, CityPersistence
├── Networking/             # NetworkService, WeatherAPIService, APIEndpoint
├── ImageCache/             # ImageCacheService protocol + two-tier implementation
├── Location/               # LocationService protocol + CLLocationManager implementation
├── Speech/                 # SpeechRecognitionService protocol + Speech framework implementation
├── ViewModels/             # WeatherViewModel
├── Views/                  # WeatherSearchView, WeatherDetailCard, WeatherIconView
├── Extensions/             # Double+Temperature (Kelvin → Fahrenheit conversion)
├── en.lproj/               # English localization
├── es.lproj/               # Spanish localization
└── Info.plist              # Permissions (Location, Microphone, Speech Recognition)

DemoTests/
├── Mocks/                  # Mock implementations for all 6 service protocols
├── WeatherViewModelTests.swift
└── WeatherResponseTests.swift
```

## Dependencies

**None.** This project uses only Apple frameworks:

| Framework | Purpose |
|-----------|---------|
| `UIKit` | App lifecycle, navigation controller, hosting controller |
| `SwiftUI` | Declarative UI for all screens |
| `Combine` | `@Published` / `@ObservedObject` reactive bindings |
| `CoreLocation` | GPS-based weather fetching |
| `Speech` | `SFSpeechRecognizer` for voice search |
| `AVFoundation` | `AVAudioEngine` for microphone input |
| `Foundation` | URLSession networking, UserDefaults persistence, JSON decoding |

## API

The app uses the [OpenWeatherMap Current Weather API](https://openweathermap.org/current).

### Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /weather?q={city}&appid={key}` | Fetch weather by city name |
| `GET /weather?lat={lat}&lon={lon}&appid={key}` | Fetch weather by GPS coordinates |
| `GET https://openweathermap.org/img/wn/{icon}@2x.png` | Weather condition icon |

### Response Model

```swift
struct WeatherResponse: Codable {
    let name: String              // City name
    let main: MainWeather         // temp, feelsLike, humidity, pressure
    let weather: [WeatherCondition] // id, main, description, icon
    let wind: Wind                // speed
    let sys: Sys                  // country
    let coord: Coordinate         // lon, lat
}
```

Temperature is returned in **Kelvin** by the API and converted to **Fahrenheit** in the UI via `Double+Temperature` extension.

### HTTP Status Code Mapping

| Status | Mapped Error |
|--------|-------------|
| 200–299 | Success |
| 401 | `.unauthorized` (invalid API key) |
| 404 | `.cityNotFound` |
| 500–599 | `.serverError` |
| Other | `.unknown(message)` |

## Error Handling

All errors flow through a centralized `WeatherError` enum conforming to `LocalizedError` and `Equatable`:

| Case | Trigger | User Message |
|------|---------|--------------|
| `invalidCity` | Empty or whitespace-only city input | "Please enter a valid city name." |
| `cityNotFound` | API returns 404 | "City not found. Please check the name and try again." |
| `networkUnavailable` | No internet connection | "Network is unavailable. Please check your connection." |
| `serverError` | API returns 5xx | "Server error. Please try again later." |
| `unauthorized` | API returns 401 | "Invalid API key. Please check your OpenWeatherMap API key." |
| `decodingFailed` | JSON parsing failure | "Failed to process weather data." |
| `locationDenied` | Location permission denied | "Location access denied. Please search for a city manually." |
| `microphoneAccessDenied` | Microphone permission denied | "Microphone access denied. Please enable it in Settings." |
| `speechRecognitionDenied` | Speech recognition denied | "Speech recognition denied. Please enable it in Settings." |
| `unknown(String)` | Catch-all | Custom message |

Errors are caught in the ViewModel, converted to localized strings via `NSLocalizedString`, and displayed in a SwiftUI `.alert()`.

## Image Caching

The app implements a **two-tier cache** for weather condition icons:

```
Request Icon
    │
    ▼
┌──────────────┐    Hit
│ Memory Cache  │──────────► Return UIImage
│ (NSCache)     │
└──────┬───────┘
       │ Miss
       ▼
┌──────────────┐    Hit
│  Disk Cache   │──────────► Promote to Memory → Return UIImage
│ (Caches/      │
│  WeatherIcons)│
└──────┬───────┘
       │ Miss
       ▼
┌──────────────┐
│   Network     │──────────► Save to Memory + Disk → Return UIImage
│ (URLSession)  │
└──────────────┘
```

- **Memory cache**: `NSCache` — instant retrieval, auto-evicts on memory pressure
- **Disk cache**: PNG files in `Caches/WeatherIcons/` — persists across app restarts
- **Network**: Downloads `@2x` icons from OpenWeatherMap

## Setup Instructions

### Prerequisites

- **Xcode 16+**
- **iOS 16.0+** deployment target
- **macOS** with Xcode command-line tools installed

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/WeatherApp.git
   cd WeatherApp
   ```

2. **Open in Xcode**
   ```bash
   open Demo.xcodeproj
   ```

3. **Configure signing**
   - Select the `Demo` target
   - Under **Signing & Capabilities**, select your development team

4. **API Key** (optional)
   - The app includes a default OpenWeatherMap API key in `Demo/Networking/APIEndpoint.swift`
   - To use your own key, replace the value in `APIEndpoint.apiKey`
   - Get a free key at [openweathermap.org/api](https://openweathermap.org/api)

5. **Build and run**
   - Select an iPhone simulator (iOS 16.0+)
   - Press `Cmd + R`

6. **Permissions**
   - On first launch, the app will request **location permission** to show local weather
   - Tapping the **microphone button** will request microphone and speech recognition permissions

### Build from command line

```bash
xcodebuild build \
  -project Demo.xcodeproj \
  -scheme Demo \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Test Cases

Run tests with `Cmd + U` in Xcode or from the command line:

```bash
xcodebuild test \
  -project Demo.xcodeproj \
  -scheme Demo \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

### WeatherViewModelTests (6 tests)

| Test | Validates |
|------|-----------|
| `testSearchWeatherSuccess` | Valid city search fetches and displays weather data |
| `testSearchWeatherEmptyCity` | Empty/whitespace input triggers validation error |
| `testSearchWeatherCityNotFound` | 404 API error displays correct error message |
| `testLocationGrantedFetchesWeather` | Location permission → weather fetched by coordinates |
| `testLocationDeniedFallsBackToLastCity` | Location denied → falls back to last persisted city |
| `testPersistenceOnSuccessfulSearch` | Successful search saves city name to UserDefaults |

### WeatherResponseTests (2 tests)

| Test | Validates |
|------|-----------|
| `testValidJSONDecoding` | Valid OpenWeatherMap JSON decodes into `WeatherResponse` |
| `testMalformedJSONDecoding` | Malformed JSON throws decoding error |

### Mock Strategy

Every service protocol has a corresponding mock in `DemoTests/Mocks/`:

| Mock | Protocol |
|------|----------|
| `MockWeatherAPIService` | `WeatherAPIServiceProtocol` |
| `MockNetworkService` | `NetworkServiceProtocol` |
| `MockImageCacheService` | `ImageCacheServiceProtocol` |
| `MockLocationService` | `LocationServiceProtocol` |
| `MockCityPersistence` | `CityPersistenceProtocol` |
| `MockSpeechRecognitionService` | `SpeechRecognitionServiceProtocol` |

Mocks support pre-configured responses (`mockResponse`) and errors (`mockError`) for deterministic testing.

## Assumptions

- **Temperature unit**: Displayed in Fahrenheit (converted from Kelvin via the API response)
- **Single city search**: The app searches for one city at a time (no multi-city/favorites list)
- **English speech recognition**: Voice search uses `en-US` locale for `SFSpeechRecognizer`
- **iOS 16+ only**: Uses modern Swift concurrency features (`async/await`, `@MainActor`, `Sendable`)
- **Internet required**: No offline mode — weather data is always fetched from the network (icons are cached)
- **Free API tier**: Uses OpenWeatherMap's free plan; rate limits may apply under heavy usage
- **Location accuracy**: Uses `kCLLocationAccuracyKilometer` — sufficient for weather (not navigation)
- **Voice search auto-submits**: When speech recognition ends naturally, the recognized city is automatically searched

## Requirements

| Requirement | Version |
|-------------|---------|
| iOS | 16.0+ |
| Swift | 5.0 |
| Xcode | 16+ |
| Devices | iPhone & iPad (Universal) |
