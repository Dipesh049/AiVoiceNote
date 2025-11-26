//
//  NoteDetailView.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 20/11/25.
//

import SwiftUI
import CoreData

/// A detailed view for viewing, editing, and managing a voice note.
///
/// This view handles:
/// - Real-time recording visualization (via `RecorderViewModel`).
/// - Transcript editing.
/// - Saving and updating `VoiceNote` Core Data entities.
struct NoteDetailView: View {
    
    // MARK: - Dependencies
    
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - View Model
    
    @StateObject private var viewModel = RecorderViewModel()
    
    // MARK: - Configuration
    
    /// The voice note being viewed.
    /// The voice note being viewed.
    ///
    /// - Note: This is a simple optional property instead of `@ObservedObject` because
    /// we need to handle cases where the note is initially `nil` (new recording).
    var note: VoiceNote?
    
    // MARK: - External Bindings
    
    @Binding var recordAction: Bool
    @Binding var amplitude: Float
    
    // MARK: - Local State
    
    @State private var editedText: String = ""
    @State private var isEditing = false
    @State private var showDiscardAlert = false
    @State private var isBackPress = false
    @State private var showDiff = false
    
    // MARK: - Body
    
    var body: some View {
        // MARK: Header Info
        VStack(alignment: .leading, spacing: 8) {
            headerMetadataView
        }
        .padding(.horizontal)
        
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: Transcript Editor
                VStack(alignment: .leading, spacing: 12) {
                    transcriptHeaderView
                    
                    transcriptTextEditor
                }
            }
            .padding(.vertical)
        }
        .navigationBarBackButtonHidden(true) // Hide default back button
        .navigationBarItems(leading: Button(action: {
            if viewModel.isRecording {
                isBackPress = true // Show alert if recording
            } else {
                dismiss() // Go back normally
            }
        }) {
            Image(systemName: "chevron.left")
        })
        .navigationTitle(note == nil ? AppStrings.newNote : AppStrings.editNote)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                saveButton
            }
        }
        // MARK: - Lifecycle & Changes
        .onChange(of: recordAction) { _, isRecording in
            handleRecordingStateChange(isRecording: isRecording)
        }
        .onAppear {
            setupView()
        }
        .onReceive(viewModel.$amplitude) { newValue in
            amplitude = newValue
        }
        .alert(isPresented: $isBackPress) {
            Alert(
                title: Text(AppStrings.goBackAlerttitle),
                message: Text(AppStrings.message),
                primaryButton: .destructive(Text(AppStrings.stopAndGoBack)) {
                    recordAction = false
                    dismiss()
                },
                secondaryButton: .cancel()
            )
        }
    }
}

// MARK: - Subviews
// Breaking down the body into smaller computed properties for readability.

private extension NoteDetailView {
    
    var headerMetadataView: some View {
        HStack {
            Label(viewModel.recordingDuration.formattedDuration, systemImage: "clock.fill")
                .font(AppFonts.body)
                .foregroundColor(AppColors.textSecondary)
            
            Spacer()
            
            Text((note?.createdAt ?? Date()).formattedDateTime)
                .font(AppFonts.caption)
                .foregroundColor(AppColors.textSecondary)
        }
    }
    
    var transcriptHeaderView: some View {
        HStack {
            Text("Transcript")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            if note != nil {
                Button(showDiff ? "hide Diff" : "show Diff") {
                    showDiff.toggle()
                }
            }
        }
        .padding(.horizontal)
    }
    
    var transcriptTextEditor: some View {
        //        TextEditor(text: viewModel.isRecording ? Binding(
        //            get: {
        //                viewModel.finalTranscription + " " + viewModel.transcript
        //            },
        //            set: { newValue in
        //                editedText = newValue
        //            }
        //        ) : $viewModel.finalTranscription)
        //        .font(AppFonts.body)
        //        .foregroundColor(AppColors.textPrimary)
        //        .frame(minHeight: 300)
        //        .padding(12)
        //        .cornerRadius(12)
        //        .padding(.horizontal)
        //        .disabled(recordAction)
        //        .onChange(of: viewModel.finalTranscription) { _, _ in
        //            checkForChanges()
        //        }
        VStack {
            DiffingUITextView(initialText: viewModel.finalTranscription , currentText: viewModel.isRecording ? Binding(
                get: {
                    viewModel.finalTranscription + " " + viewModel.transcript
                },
                set: { newValue in
                    editedText = newValue
                }
            ) : $editedText, isHighlightingEnabled: note == nil ? false : true)
            .font(AppFonts.body)
            .foregroundColor(AppColors.textPrimary)
            .frame(minHeight: 300)
            .cornerRadius(12)
            .padding(.horizontal)
            .disabled(recordAction)
            .onChange(of: editedText) { _, _ in

            }
            if note != nil && showDiff {
                Divider()
                
                Text("Difference")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                FullDiffDisplay(initialText: viewModel.finalTranscription, currentText: editedText)
                    .padding()
            }
        }
    }
    
    var saveButton: some View {
        Button(AppStrings.save) {
            saveChanges()
            dismiss()
        }
        .font(AppFonts.bodyBold)
        .foregroundColor(AppColors.textPrimary)
    }
}

// MARK: - Actions & Logic

private extension NoteDetailView {
    
    /// Configures the view state when the view appears.
    func setupView() {
        viewModel.voiceNote = note
        viewModel.recordingDuration = note?.duration ?? 0.0
        viewModel.finalTranscription = note?.transcript ?? ""
        
        // Only load text if the note exists
        if let note = note {
            editedText = note.displayTranscript
        } else {
            // If no note exists, assume we are starting a new recording immediately
            Task {
                await viewModel.startRecording()
            }
        }
        
    }
    
    /// Handles the toggle of the external recording binding.
    func handleRecordingStateChange(isRecording: Bool) {
        if isRecording {
            // Parent set recordAction to true -> Start Recording
            viewModel.finalTranscription = editedText
            Task {
                await viewModel.startRecording()
            }
        } else {
            editedText += viewModel.transcript
            // Parent set recordAction to false -> Stop Recording
            Task {
                await viewModel.stopRecording()
            }
        }
    }
    
    /// Saves the current state to Core Data.
    ///
    /// Handles both updating an existing note and creating a new one if `note` is nil.
    func saveChanges() {
        
        if viewModel.isRecording { recordAction = false }
        // Attempt to find existing note in Core Data
        let noteToSave: VoiceNote
        
        if let existingNote = note {
            // If note object is passed, try to fetch it from Core Data to ensure it's up to date
            let fetchRequest: NSFetchRequest<VoiceNote> = VoiceNote.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "id == %@", existingNote.id as CVarArg)
            fetchRequest.fetchLimit = 1
            
            do {
                let results = try viewContext.fetch(fetchRequest)
                if let foundNote = results.first {
                    noteToSave = foundNote
                } else {
                    // If not found, use the existing object (could happen if context changed)
                    noteToSave = existingNote
                }
            } catch {
                print("Error fetching existing note: \(error)")
                // Fallback: just use the passed note object
                noteToSave = existingNote
            }
        } else {
            // Create new note
            let newNote = VoiceNote(context: viewContext)
            newNote.id = UUID()
            newNote.createdAt = Date()
            noteToSave = newNote
        }
        
        // Update fields
        noteToSave.modifieddAt = Date()
        editedText += viewModel.transcript
        noteToSave.transcript = editedText
        noteToSave.duration = viewModel.recordingDuration
        
        // Save context
        do {
            try viewContext.save()
            
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } catch {
            let nsError = error as NSError
            print("Error saving note: \(nsError), \(nsError.userInfo)")
        }
    }
    
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let note = VoiceNote(context: context)
    note.id = UUID()
    note.createdAt = Date()
    note.modifieddAt = Date()
    note.duration = 125.0
    note.transcript = "This is a sample voice note transcript that can be edited by the user."
    
    return NavigationStack {
        NoteDetailView(note: note, recordAction: .constant(false), amplitude: .constant(1.0))
    }
    .environment(\.managedObjectContext, context)
}


