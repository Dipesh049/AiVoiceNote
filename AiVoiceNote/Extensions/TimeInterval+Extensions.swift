//
//  TimeInterval+Extensions.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import Foundation

extension TimeInterval {
    /// Converts seconds into a formatted MM:SS string
    /// Example: 125 seconds -> "02:05"
    var formattedDuration: String {
        let totalSeconds = Int(self)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Converts seconds into a formatted string with hours if needed
    /// Example: 3665 seconds -> "1:01:05"
    var formattedDurationWithHours: String {
        let totalSeconds = Int(self)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}


