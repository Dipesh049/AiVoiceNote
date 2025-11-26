//
//  PermissionManager.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 26/11/25.
//

import SwiftUI
import AVFoundation
import Speech
import Combine

final class PermissionManager: ObservableObject {
    static let shared = PermissionManager()
    private init() {}
    
    // MARK: - Published state for SwiftUI alerts
    @Published var showPermissionAlert = false
    @Published var alertMessage = ""
    
    // MARK: - Microphone Permission
    
    /// Checks current microphone status without requesting
    var micStatus: AVAudioSession.RecordPermission {
        AVAudioSession.sharedInstance().recordPermission
    }
    
    /// Requests microphone access
    func requestMicrophonePermission() async -> Bool {
        let granted = await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        
        if !granted {
            await MainActor.run {
                alertMessage = "Microphone access is denied. Please enable it in Settings."
                showPermissionAlert = true
            }
        }
        
        return granted
    }
    
    // MARK: - Speech Recognition Permission
    
    /// Checks current speech recognition status without requesting
    var speechStatus: SFSpeechRecognizerAuthorizationStatus {
        SFSpeechRecognizer.authorizationStatus()
    }
    
    /// Requests speech recognition access
    func requestSpeechPermission() async -> Bool {
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        
        let isAuthorized = (status == .authorized)
        
        if !isAuthorized {
            await MainActor.run {
                alertMessage = "Speech recognition access is denied. Please enable it in Settings."
                showPermissionAlert = true
            }
        }
        
        return isAuthorized
    }
    
    // MARK: - Helper Methods
    
    /// Checks if both permissions are currently granted
    var areAllPermissionsGranted: Bool {
        return micStatus == .granted && speechStatus == .authorized
    }
    
    /// Open App Settings
    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
