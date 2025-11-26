//
//  SpeechAnalyzerService.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

@preconcurrency import Foundation
import Speech
import AVFoundation
import UIKit

/// Actor that handles speech recognition and audio processing
/// All audio operations run on a background thread to prevent UI blocking
actor SpeechAnalyzerService {
    
    // MARK: - Properties
    
    private var audioEngine: AVAudioEngine?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    
    private var audioSessionObserverTokens: [NSObjectProtocol] = []
    
    private var isRecognizing = false
    private var currentTranscript: String = ""
    
    // MARK: - Callbacks
    
    /// Called when new transcript text is available
    var onTranscriptUpdate: ((String) -> Void)?
    
    var onFinalTranscriptUpdate: ((String) -> Void)?
    
    var onAudioLevelUpdate: ((Float) -> Void)?

    /// Called when an error occurs
    var onError: ((Error) -> Void)?
    
    // MARK: - Initialization
    
    init() {
        // Initialize speech recognizer with device locale
        speechRecognizer = SFSpeechRecognizer(locale: Locale.current)
    }
    
    // MARK: - Public Methods
    
    /// Checks if speech recognition is available
    func isAvailable() -> Bool {
        guard let recognizer = speechRecognizer else { return false }
        return recognizer.isAvailable
    }
    
    /// Starts speech recognition
    func startRecognition() async throws {
        guard !isRecognizing else {
            throw SpeechAnalyzerError.alreadyRecognizing
        }
        
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw SpeechAnalyzerError.recognitionUnavailable
        }
        
        // Verify Authorization (Managed externally, but double-checked here)
        let authStatus = SFSpeechRecognizer.authorizationStatus()
        guard authStatus == .authorized else {
            throw SpeechAnalyzerError.authorizationDenied
        }
        
        // Reset transcript
        currentTranscript = ""
        isRecognizing = true
        
        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            isRecognizing = false
            throw SpeechAnalyzerError.audioSessionError(error)
        }
        
        setupAudioSessionObservers()
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else {
            isRecognizing = false
            throw SpeechAnalyzerError.requestCreationFailed
        }
        
        request.shouldReportPartialResults = true
        
        // Create audio engine
        audioEngine = AVAudioEngine()
        guard let engine = audioEngine else {
            isRecognizing = false
            throw SpeechAnalyzerError.engineCreationFailed
        }
        
        // Get input node
        let inputNode = engine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        // Install tap to capture audio
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            guard let self = self else { return }
            self.recognitionRequest?.append(buffer)
            
            // Compute audio level (RMS)
            let rms = self.computeRMS(buffer: buffer)
            let normalized = max(0, min(rms * 10, 1)) // normalize 0 → 1
            
            Task { @MainActor in
                await self.onAudioLevelUpdate?(normalized)
            }
        }
        
        // Prepare and start engine
        engine.prepare()
        do {
            try engine.start()
        } catch {
            isRecognizing = false
            throw SpeechAnalyzerError.engineStartFailed(error)
        }
        
        // Start recognition task
        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { [weak self] in
                guard let self = self else { return }
                
                if let error = error {
                    // Ignore "User cancelled" error (code 203)
                    if (error as NSError).code == 203 { return }
                    await self.handleError(error)
                    return
                }
                
                if let result = result {
                    let transcript = result.bestTranscription.formattedString
                    await self.updateTranscript(transcript)
                    
                    if result.isFinal {
                        await self.stopRecognition()
                    }
                }
            }
        }
    }
    
    func computeRMS(buffer: AVAudioPCMBuffer) -> Float {
        guard let channelData = buffer.floatChannelData?[0] else { return 0 }
        let frameLength = Int(buffer.frameLength)

        let samples = UnsafeBufferPointer(start: channelData, count: frameLength)
        let squares = samples.map { $0 * $0 }
        let mean = squares.reduce(0, +) / Float(frameLength)
        return sqrt(mean)
    }

    /// Stops speech recognition
    func stopRecognition() async {
        removeAudioSessionObservers()
        
        guard isRecognizing else { return }
        isRecognizing = false
        
        // Stop recognition task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        // Stop audio engine
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        
        // End recognition request
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        
        // Deactivate audio session
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Error deactivating audio session: \(error)")
        }
    }
    
    /// Gets the current transcript
    func getCurrentTranscript() -> String {
        return currentTranscript
    }
    
    /// Resets the transcript
    func resetTranscript() {
        currentTranscript = ""
    }
    
    // MARK: - Private Methods
    
    private func updateTranscript(_ text: String) async {
        currentTranscript = text
        onTranscriptUpdate?(text)
    }
    
    private func handleError(_ error: Error) async {
        isRecognizing = false
        await stopRecognition()
        
        if let speechError = error as? SpeechAnalyzerError {
            onError?(speechError)
        } else {
            onError?(SpeechAnalyzerError.recognitionError(error))
        }
    }
    
    // MARK: - Audio Session Observers
    
    private func setupAudioSessionObservers() {
        removeAudioSessionObservers()
        
        let center = NotificationCenter.default
        let queue = OperationQueue.main
        
        // Interruption Observer
        let interruptionToken = center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: queue
        ) { [weak self] notification in
            guard let self = self else { return }
            guard let userInfo = notification.userInfo,
                  let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
            
            Task {
                if type == .began {
                    await self.stopRecognition()
                    await self.onError?(SpeechAnalyzerError.audioSessionError(
                        NSError(domain: "AudioSession", code: 1, userInfo: [NSLocalizedDescriptionKey: "Recording interrupted"])
                    ))
                }
            }
        }
        audioSessionObserverTokens.append(interruptionToken)
        
        // Route Change Observer
        let routeChangeToken = center.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: nil,
            queue: queue
        ) { [weak self] notification in
            guard let self = self else { return }
            guard let userInfo = notification.userInfo,
                  let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }
            
            Task {
                if reason == .oldDeviceUnavailable {
                    await self.stopRecognition()
                    await self.onError?(SpeechAnalyzerError.audioSessionError(
                        NSError(domain: "AudioSession", code: 2, userInfo: [NSLocalizedDescriptionKey: "Headphones unplugged"])
                    ))
                }
            }
        }
        audioSessionObserverTokens.append(routeChangeToken)
    }
    
    private func removeAudioSessionObservers() {
        audioSessionObserverTokens.forEach { NotificationCenter.default.removeObserver($0) }
        audioSessionObserverTokens.removeAll()
    }
    
    deinit {
        let tokens = audioSessionObserverTokens
        if !tokens.isEmpty {
            DispatchQueue.main.async {
                tokens.forEach { NotificationCenter.default.removeObserver($0) }
            }
        }
        debugPrint("deinit: SpeechAnalyzerService")
    }
}

// MARK: - Error Types

enum SpeechAnalyzerError: LocalizedError {
    case alreadyRecognizing
    case recognitionUnavailable
    case authorizationDenied
    case audioSessionError(Error)
    case requestCreationFailed
    case engineCreationFailed
    case engineStartFailed(Error)
    case recognitionError(Error)
    
    var errorDescription: String? {
        switch self {
        case .alreadyRecognizing: return "Speech recognition is already in progress"
        case .recognitionUnavailable: return AppStrings.speechRecognitionUnavailableMessage
        case .authorizationDenied: return AppStrings.permissionDeniedMessage
        case .audioSessionError(let error): return "Audio session error: \(error.localizedDescription)"
        case .requestCreationFailed: return "Failed to create recognition request"
        case .engineCreationFailed: return "Failed to create audio engine"
        case .engineStartFailed(let error): return "Failed to start audio engine: \(error.localizedDescription)"
        case .recognitionError(let error): return "Recognition error: \(error.localizedDescription)"
        }
    }
}
