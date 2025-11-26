//
//  AppStrings.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import Foundation

/// Centralized string constants for the app
/// All user-facing text should be defined here to avoid magic strings
struct AppStrings {
    // MARK: - Navigation & Titles
    static let appTitle = "Voice Notes"
    static let newNote = "New Note"
    static let editNote = "Edit Note"
    static let voiceNotes = "Voice Notes"
    
    // MARK: - Recording
    static let tapToRecord = "Tap to Record"
    
    // MARK: - Buttons
    static let save = "Save"
    static let cancel = "Cancel"
    static let delete = "Delete"
    static let edit = "Edit"
    static let discard = "Discard"
    
    // MARK: - Empty States
    static let noNotes = "No Notes Yet"
    static let noNotesDescription = "Tap the record button to create your first voice note"
    static let noTranscript = "No transcript available"
    
    // MARK: - Alerts & Errors
    static let permissionDenied = "Microphone Permission Denied"
    static let permissionDeniedMessage = "Please enable microphone access in Settings to record voice notes."
    static let speechRecognitionUnavailable = "Speech Recognition Unavailable"
    static let speechRecognitionUnavailableMessage = "Speech recognition is not available on this device or in your region."
    static let audioSessionError = "Audio Session Error"
    static let goBackAlerttitle = "Recording in Progress"
    static let message = "Do you want to stop recording and go back without saving?"
    static let stopAndGoBack = "Stop & Go Back"
    
    // MARK: - Settings
    static let openSettings = "Open Settings"
    static let ok = "OK"
    
    // MARK: - Time Formats
    static let justNow = "Just now"
    static let minutesAgo = "%d min ago"
    static let hoursAgo = "%d hr ago"
    static let daysAgo = "%d days ago"
}


