//
//  Date+Extensions.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import Foundation

extension Date {
    /// Returns a formatted date string (e.g., "Nov 20, 2025")
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
    
    /// Returns a formatted time string (e.g., "3:45 PM")
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    /// Returns a formatted date and time string (e.g., "Nov 20, 2025 at 3:45 PM")
    var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    /// Returns a relative time string (e.g., "Just now", "5 min ago", "2 days ago")
    var relativeTimeString: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.minute, .hour, .day], from: self, to: now)
        
        if let day = components.day, day != 0 {
            return String(format: AppStrings.daysAgo, day)
        } else if let minute = components.minute, minute < 1 {
            return AppStrings.justNow
        } else if let minute = components.minute, minute < 60 {
            return String(format: AppStrings.minutesAgo, minute)
        } else if let hour = components.hour, hour < 24 {
            return String(format: AppStrings.hoursAgo, hour)
        } else {
            return formattedDate
        }
    }
}


