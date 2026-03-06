@testable import Demo

/// Mock implementation of SpeechRecognitionServiceProtocol for unit testing.
final class MockSpeechRecognitionService: SpeechRecognitionServiceProtocol, @unchecked Sendable {

    var mockTexts: [String] = []
    var mockError: Error?
    var stopCalled = false

    func startRecognition() async throws -> AsyncStream<String> {
        if let error = mockError {
            throw error
        }
        let texts = mockTexts
        return AsyncStream { continuation in
            for text in texts {
                continuation.yield(text)
            }
            continuation.finish()
        }
    }

    func stopRecognition() {
        stopCalled = true
    }
}
