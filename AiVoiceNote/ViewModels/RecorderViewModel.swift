//
//  RecorderViewModel.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel that manages recording state, timer, and coordinates with SpeechAnalyzerService
//@MainActor
final class RecorderViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var isRecording = false
    @Published var transcript = ""
    @Published var recordingDuration: TimeInterval = 0
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var amplitude: Float = 0
    @Published var finalTranscription: String = ""

    // MARK: - Private Properties
    
    let speechService = SpeechAnalyzerService()
    private var timer: Timer?
    
    var voiceNote: VoiceNote? = nil
    
    // MARK: - Initialization
    
    init() {
        setupSpeechServiceCallbacks()
    }
    
    // MARK: - Public Methods
    
    /// Starts recording
    func startRecording() async {
        // 1. Check Permissions via PermissionManager
        let pm = PermissionManager.shared
        
        let isMicAuthorized = await pm.requestMicrophonePermission()
        guard isMicAuthorized else {
            // PermissionManager handles the alert/UI state for denial
            return
        }
        
        let isSpeechAuthorized = await pm.requestSpeechPermission()
        guard isSpeechAuthorized else {
            // PermissionManager handles the alert/UI state for denial
            return
        }
        
        // 2. Check Service Availability
        let isAvailable = await speechService.isAvailable()
        guard isAvailable else {
            errorMessage = AppStrings.speechRecognitionUnavailableMessage
            showError = true
            return
        }
        
        // 3. Start Recording
        do {
            isRecording = true
            transcript = ""
            
            // Start timer
            startTimer()
            
            // Start speech recognition
            try await speechService.startRecognition()
        } catch {
            isRecording = false
            stopTimer()
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    /// Stops recording
    func stopRecording() async {
        isRecording = false
        stopTimer()
        finalTranscription += " \(transcript)"
        transcript = ""
        await speechService.stopRecognition()
    }
    
    /// Resets the recording state
    func reset() {
        isRecording = false
        recordingDuration = 0
        transcript = ""
        stopTimer()
    }
    
    // MARK: - Private Methods
    
    private func setupSpeechServiceCallbacks() {
        Task {
            await speechService.onTranscriptUpdate = { [weak self] text in
                Task { @MainActor in
                    if !(self?.isRecording ?? true) {return}
                    self?.transcript = text
                }
            }
            
            await speechService.onAudioLevelUpdate = { [weak self] level in
                Task { @MainActor in
                    self?.amplitude = level
                }
            }
            
            await speechService.onError = { [weak self] error in
                Task { @MainActor in
                    self?.isRecording = false
                    self?.stopTimer()
                    self?.errorMessage = error.localizedDescription
                    self?.showError = true
                }
            }
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.recordingDuration += 0.1
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        debugPrint("deinit: RecorderViewModel")
        stopTimer()
    }
}
