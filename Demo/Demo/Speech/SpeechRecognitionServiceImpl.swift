import Speech
import AVFoundation

/// Concrete implementation of SpeechRecognitionServiceProtocol using Apple's Speech framework.
/// Uses SFSpeechRecognizer with AVAudioEngine for real-time speech-to-text transcription.
final class SpeechRecognitionServiceImpl: SpeechRecognitionServiceProtocol, @unchecked Sendable {

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    func startRecognition() async throws -> AsyncStream<String> {
        // Request speech recognition permission
        let speechAuthorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        guard speechAuthorized else {
            throw WeatherError.speechRecognitionDenied
        }

        // Request microphone permission
        let micAuthorized = await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        guard micAuthorized else {
            throw WeatherError.microphoneAccessDenied
        }

        // Stop any existing session
        stopRecognition()

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        self.recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        return AsyncStream { continuation in
            self.recognitionTask = self.speechRecognizer?.recognitionTask(with: request) { result, error in
                if let result = result {
                    let text = result.bestTranscription.formattedString
                    continuation.yield(text)

                    if result.isFinal {
                        continuation.finish()
                    }
                }

                if error != nil {
                    continuation.finish()
                }
            }

            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                request.append(buffer)
            }

            do {
                try self.audioEngine.start()
            } catch {
                continuation.finish()
            }

            continuation.onTermination = { @Sendable _ in
                self.stopRecognition()
            }
        }
    }

    func stopRecognition() {
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest?.endAudio()
        recognitionRequest = nil

        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
    }
}
