import Foundation

/// Protocol for speech recognition — returns an AsyncStream of partial transcription results.
/// Abstracted for dependency injection and testability.
protocol SpeechRecognitionServiceProtocol: Sendable {
    /// Starts real-time speech recognition and returns a stream of partial transcription results.
    /// - Returns: An AsyncStream emitting recognized text as it is spoken.
    /// - Throws: WeatherError if microphone or speech recognition permission is denied.
    func startRecognition() async throws -> AsyncStream<String>
    /// Stops the current recognition session, ending the audio engine and recognition request.
    func stopRecognition()
}
