//
//  VoiceNoteListView.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI
import CoreData

struct VoiceNoteListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    // 1. ViewModel
    @StateObject private var viewModel = VoiceNoteListViewModel()
    
    // 2. Navigation State
    @StateObject private var router = Router()
    
    // 3. Permission Manager (Observed directly for Alerts)
    @ObservedObject private var permissionManager = PermissionManager.shared
    
    // 4. For controlling Record button
    @State private var showRecorder = false
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \VoiceNote.modifieddAt, ascending: false)],
        animation: .default
    )
    private var notes: FetchedResults<VoiceNote>
    
    @Namespace private var animation
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            // MARK: - Layer 1: Navigation Stack
            NavigationStack(path: $router.path) {
                VStack(spacing: 0) {
                    if notes.isEmpty {
                        emptyStateView
                    } else {
                        List {
                            ForEach(notes) { note in
                                Button {
                                    navigateToNote(note)
                                } label: {
                                    NoteRow(note: note)
                                        .id(note.modifieddAt)
                                }
                            }
                            .onDelete { offsets in
                                // Delegate logic to ViewModel
                                viewModel.deleteNotes(offsets: offsets, notes: notes, context: viewContext)
                            }
                        }
                        .listStyle(.insetGrouped)
                    }
                }
                .navigationTitle(AppStrings.voiceNotes)
                .safeAreaInset(edge: .bottom) {
                    Color.clear.frame(height: 100)
                }
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .noteDetailView(let note, let recordAction):
                        NoteDetailView(note: note, recordAction: recordAction, amplitude: $viewModel.amplitude)
                            .safeAreaInset(edge: .bottom) {
                                Color.clear.frame(height: 100)
                            }
                    }
                }
                // Permission Alert
                .alert(isPresented: $permissionManager.showPermissionAlert) {
                    Alert(
                        title: Text("Permission Required"),
                        message: Text(permissionManager.alertMessage),
                        primaryButton: .default(Text("Settings"), action: {
                            permissionManager.openSettings()
                        }),
                        secondaryButton: .cancel()
                    )
                }
            }
            
            // MARK: - Layer 2: Floating Controls
            ZStack(alignment: .bottom) {
                if !showRecorder {
                    // Collapsed Mic Button
                    HStack {
                        Spacer()
                        Button {
                            handleMicTap()
                        } label: {
                            Image(systemName: "mic.fill")
                                .font(.title.weight(.semibold))
                                .foregroundColor(.white)
                                .frame(width: 72, height: 72)
                                .background(AppColors.brandBlue)
                                .clipShape(Circle())
                                .shadow(radius: 4, y: 4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                        .matchedGeometryEffect(id: "recordingControls", in: animation)
                    }
                } else {
                    // Expanded Recorder Controls
                    HStack(spacing: 15) {
                        // Visualizer (Using ViewModel data)
                        HStack {
                            AudioVisualizerView(amplitude: $viewModel.amplitude)
                                .padding(.horizontal, 16)
                        }
                        .frame(height: 72)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule().fill(Color(uiColor: .secondarySystemBackground))
                        )
                        .clipShape(Capsule())
                        .shadow(radius: 2)
                        
                        // Stop Button
                        Button {
                            stopRecording()
                        } label: {
                            Image(systemName: "stop.fill")
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                                .frame(width: 72, height: 72)
                                .background(Color.red)
                                .clipShape(Circle())
                                .shadow(radius: 2)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .matchedGeometryEffect(id: "recordingControls", in: animation)
                }
            }
        }
    }
    
    // MARK: - Navigation & UI Logic (Kept in View)
    
    private func navigateToNote(_ note: VoiceNote) {
        router.push(.noteDetailView(note: note, recordAction: $showRecorder))
    }
    
    private func handleMicTap() {
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showRecorder = true
        }
        
        // Navigation Logic
        if router.path.isEmpty {
            createNewNoteAndPush()
        } else {
            print("Already in detail view, start re-recording")
        }
    }
    
    private func createNewNoteAndPush() {
        router.push(.noteDetailView(note: nil, recordAction: $showRecorder))
    }
    
    private func stopRecording() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showRecorder = false
        }
    }
    
    // MARK: - View Helpers
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(AppColors.textSecondary)
            Text(AppStrings.noNotes)
                .font(AppFonts.title2)
                .foregroundColor(AppColors.textPrimary)
            Text(AppStrings.noNotesDescription)
                .font(AppFonts.body)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
    }
}

#Preview {
    VoiceNoteListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
