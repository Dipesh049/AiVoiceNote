//
//  AiVoiceNoteApp.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI
import CoreData

@main
struct AiVoiceNoteApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {  
                VoiceNoteListView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
