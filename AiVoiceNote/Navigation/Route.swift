//
//  Route.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 23/11/25.
//

import SwiftUI

/// Represents all possible navigation routes in the app
enum Route: Hashable, Identifiable, Equatable {
    case noteDetailView(note: VoiceNote?, recordAction: Binding<Bool>)
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    var id: String {
        switch self {
        case .noteDetailView:
            return "NoteDetailView"
        }
    }
    static func == (lhs: Route, rhs: Route) -> Bool {
        switch (lhs, rhs) {
        case (.noteDetailView, .noteDetailView):
            return true
        }
    }
}
