//
//  Router.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 23/11/25.
//

import SwiftUI
import Combine


/// Manages navigation state and provides navigation methods
class Router: ObservableObject {
    @Published var path = NavigationPath()

    func push(_ route: Route) {
        path.append(route)
    }

    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func popToRoot() {
        path = NavigationPath()
    }
}

