//
//  VoiceNoteListViewModel.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI
import CoreData
import Combine

class VoiceNoteListViewModel: ObservableObject {
    
    // MARK: - Data Properties
    // We keep amplitude here as it represents stream data,
    // but you could also keep it in the View if you consider it pure UI state.
    @Published var amplitude: Float = 0
    
    // MARK: - Business Logic
    
    /// Handles deletion of notes from Core Data
    func deleteNotes(offsets: IndexSet, notes: FetchedResults<VoiceNote>, context: NSManagedObjectContext) {
        withAnimation {
            offsets.map { notes[$0] }.forEach(context.delete)
            
            do {
                try context.save()
            } catch {
                // In a real app, you might want to handle this error via a published property
                print("Error saving context after delete: \(error)")
            }
        }
    }
}
