import Foundation

/// Defines all possible error types that can occur in the weather app.
/// Each case provides a user-friendly description through the LocalizedError protocol.
enum WeatherError: LocalizedError, Equatable {
    /// The user entered an empty or invalid city name.
    case invalidCity
    /// The API returned 404 — the city was not found.
    case cityNotFound
    /// The device has no internet connection.
    case networkUnavailable
    /// The API returned a 5xx server error.
    case serverError
    /// The API returned 401 — the API key is invalid or expired.
    case unauthorized
    /// The JSON response could not be decoded into the expected model.
    case decodingFailed
    /// The user denied location permission or location services are restricted.
    case locationDenied
    /// The user denied microphone access required for voice search.
    case microphoneAccessDenied
    /// The user denied speech recognition permission required for voice search.
    case speechRecognitionDenied
    /// A catch-all error with a custom message for unexpected failures.
    case unknown(String)

    /// Returns a human-readable error message for display in the UI alert.
    var errorDescription: String? {
        switch self {
        case .invalidCity:
            return NSLocalizedString("error_invalid_city", comment: "")
        case .cityNotFound:
            return NSLocalizedString("error_city_not_found", comment: "")
        case .networkUnavailable:
            return NSLocalizedString("error_network_unavailable", comment: "")
        case .serverError:
            return NSLocalizedString("error_server", comment: "")
        case .unauthorized:
            return NSLocalizedString("error_unauthorized", comment: "")
        case .decodingFailed:
            return NSLocalizedString("error_decoding_failed", comment: "")
        case .locationDenied:
            return NSLocalizedString("error_location_denied", comment: "")
        case .microphoneAccessDenied:
            return NSLocalizedString("error_microphone_denied", comment: "")
        case .speechRecognitionDenied:
            return NSLocalizedString("error_speech_recognition_denied", comment: "")
        case .unknown(let message):
            return message
        }
    }
}
