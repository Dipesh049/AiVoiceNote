//
//  AppFonts.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI

/// Centralized font/text style definitions for the app
struct AppFonts {
    // MARK: - Title Styles
    static let largeTitle = Font.largeTitle.weight(.bold)
    static let title = Font.title.weight(.semibold)
    static let title2 = Font.title2.weight(.semibold)
    static let title3 = Font.title3.weight(.medium)
    
    // MARK: - Body Styles
    static let body = Font.body
    static let bodyBold = Font.body.weight(.semibold)
    static let bodyMedium = Font.body.weight(.medium)
    
    // MARK: - Caption Styles
    static let caption = Font.caption
    static let caption2 = Font.caption2
    static let captionBold = Font.caption.weight(.semibold)
    
    // MARK: - Headline Styles
    static let headline = Font.headline
    static let subheadline = Font.subheadline
    
    // MARK: - Custom Styles
    static let notePreview = Font.system(size: 15, weight: .regular, design: .default)
    static let duration = Font.system(size: 13, weight: .medium, design: .monospaced)
    static let recordingTimer = Font.system(size: 32, weight: .bold, design: .monospaced)
}


