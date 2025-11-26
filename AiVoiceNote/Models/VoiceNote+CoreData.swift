//
//  VoiceNote+CoreData.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import Foundation
import CoreData

/// Core Data model for VoiceNote
/// Represents a single voice note with transcription and editing capabilities
@objc(VoiceNote)
public class VoiceNote: NSManagedObject {
    
}

extension VoiceNote {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<VoiceNote> {
        return NSFetchRequest<VoiceNote>(entityName: "VoiceNote")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var createdAt: Date
    @NSManaged public var modifieddAt: Date
    @NSManaged public var duration: Double
    @NSManaged public var transcript: String?
    
    /// Returns the display transcript
    var displayTranscript: String {
        return transcript ?? AppStrings.noTranscript
    }
}

extension VoiceNote : Identifiable {
    
}


