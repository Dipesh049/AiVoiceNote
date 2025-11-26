//
//  PersistenceController.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import CoreData

final class PersistenceController {
    static let shared = PersistenceController()
    
    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController()
        let viewContext = result.container.viewContext
        
        // Create sample data for previews
        for i in 0..<5 {
            let note = VoiceNote(context: viewContext)
            note.id = UUID()
            note.createdAt = Date().addingTimeInterval(-Double(i * 3600))
            note.modifieddAt = Date().addingTimeInterval(-Double(i * 3600))
            note.duration = Double.random(in: 30...300)
            note.transcript = "This is a sample voice note transcript number \(i + 1). It demonstrates how the app displays voice notes."
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
    
    let container: NSPersistentContainer
    
    init() {
        
        // Create container with the programmatic model
        container = NSPersistentContainer(name: "AiVoiceNote")
        
        // Load the persistent stores
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
    }
    
    /// Saves the context if there are changes
    func save() throws {
        let context = container.viewContext
        if context.hasChanges {
            try context.save()
        }
    }
}

