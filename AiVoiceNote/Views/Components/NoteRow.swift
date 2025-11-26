//
//  NoteRow.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI
import CoreData

/// Reusable row component for displaying a voice note in the list
struct NoteRow: View {
    let note: VoiceNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Preview text
            Text(note.displayTranscript)
                .font(AppFonts.notePreview)
                .foregroundColor(AppColors.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            HStack {
                // Duration
                Label(note.duration.formattedDuration, systemImage: "clock.fill")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Spacer()
                
                // Date
                Text(note.modifieddAt.relativeTimeString)
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let note = VoiceNote(context: context)
    note.id = UUID()
    note.createdAt = Date()
    note.modifieddAt = Date()
    note.duration = 125.0
    note.transcript = "This is a sample voice note transcript that demonstrates how notes are displayed in the list."
    
    return NoteRow(note: note)
        .padding()
        .environment(\.managedObjectContext, context)
}


