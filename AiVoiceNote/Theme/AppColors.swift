//
//  AppColors.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI

/// Centralized color definitions for the app
/// All colors used throughout the app should be defined here
struct AppColors {
    // MARK: - Brand Colors
    static let brandBlue = Color(red: 0.0, green: 0.478, blue: 1.0)
    static let brandBlueDark = Color(red: 0.0, green: 0.35, blue: 0.8)
    
    // MARK: - Recording Colors
    static let recordingRed = Color(red: 1.0, green: 0.231, blue: 0.188)
    static let recordingRedDark = Color(red: 0.8, green: 0.15, blue: 0.1)
    
    // MARK: - Background Colors
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    static let backgroundTertiary = Color(.tertiarySystemBackground)
    
    // MARK: - Text Colors
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)
    static let textTertiary = Color(.tertiaryLabel)
    
    // MARK: - Accent Colors
    static let accentGreen = Color(red: 0.2, green: 0.78, blue: 0.35)
    static let accentOrange = Color(red: 1.0, green: 0.584, blue: 0.0)
    
    // MARK: - Waveform Colors
    static let waveformActive = Color(red: 0.0, green: 0.478, blue: 1.0)
    static let waveformInactive = Color(.systemGray4)
    
    // MARK: - Badge Colors
    static let badgeBackground = Color(red: 1.0, green: 0.8, blue: 0.0)
    static let badgeText = Color(red: 0.2, green: 0.2, blue: 0.2)
}


