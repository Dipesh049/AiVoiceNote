//
//  DiffChunk.swift
//  AiVoiceNote
//
//  Created by Dipesh Patel on 25/11/25.
//


import Foundation
import UIKit
import SwiftUI

// MARK: - 1. Data Structures for Diffing (Unchanged)

/// Represents the type of change applied to an entire line or a character sequence.
enum ChangeType {
    case insertion, deletion, unchanged, modified
}

// --- Character-Based Diff Item (Used for INLINE color styling in UITextView) ---
struct DiffItem: Identifiable {
    let id = UUID()
    let content: String
    let type: ChangeType
}

// --- Line-Based Diff Item (Used for BADGE display in FullDiffDisplay) ---
struct LineDiffItem: Identifiable {
    let id = UUID()
    let content: String // The line of text
    let type: ChangeType
    
    var badge: String {
        switch type {
        case .insertion: return "+"
        case .deletion: return "-"
        case .unchanged, .modified: return " "
        }
    }
}

// MARK: - 2. Diffing Utility (Character-Based - Used for inline styling)

/// Calculates the difference between the initial (original) and current strings character by character.
func calculateDiff(initial: String, current: String) -> [DiffItem] {
    let initialChars = Array(initial)
    let currentChars = Array(current)
    var diff: [DiffItem] = []

    var i = 0 // pointer for initialChars (prefix start)
    var j = 0 // pointer for currentChars (prefix start)

    // 1. Find common prefix
    while i < initialChars.count && j < currentChars.count && initialChars[i] == currentChars[j] {
        i += 1
        j += 1
    }

    var endI = initialChars.count - 1 // pointer for initialChars (suffix end)
    var endJ = currentChars.count - 1 // pointer for currentChars (suffix end)

    // 2. Find common suffix (only if the middle sections haven't crossed)
    while endI >= i && endJ >= j && initialChars[endI] == currentChars[endJ] {
        endI -= 1
        endJ -= 1
    }

    // A. Add unchanged prefix
    if i > 0 {
        let prefix = String(initialChars[0..<i])
        diff.append(DiffItem(content: prefix, type: .unchanged))
    }

    // B. Add deletions (remaining middle of initial)
    if endI >= i {
        let deletions = String(initialChars[i...endI])
        diff.append(DiffItem(content: deletions, type: .deletion))
    }

    // C. Add insertions (remaining middle of current)
    if endJ >= j {
        let insertions = String(currentChars[j...endJ])
        diff.append(DiffItem(content: insertions, type: .insertion))
    }

    // D. Add unchanged suffix (FIX: Ensured integer-based indexing for Array slicing)
    if endI < initialChars.count - 1 {
        let suffixStart = endI + 1
        let suffix = String(initialChars[suffixStart..<initialChars.count])
        diff.append(DiffItem(content: suffix, type: .unchanged))
    }

    return diff
}

// MARK: - 2. Diffing Utility (Line-Based - Used for badge display)

/// Calculates the difference between the initial (original) and current strings, line by line.
/// This uses a simplified line-based diff approach necessary for the GitHub badge display.
func calculateLineDiff(initial: String, current: String) -> [LineDiffItem] {
    let initialLines = initial.components(separatedBy: .newlines)
    let currentLines = current.components(separatedBy: .newlines)
    
    // We use a simplified patience-like diff for finding common lines
    
    var diff: [LineDiffItem] = []
    var i = 0 // pointer for initialLines
    var j = 0 // pointer for currentLines
    
    while i < initialLines.count || j < currentLines.count {
        let initialLine = i < initialLines.count ? initialLines[i] : nil
        let currentLine = j < currentLines.count ? currentLines[j] : nil
        
        if initialLine == currentLine && initialLine != nil {
            // Unchanged line
            diff.append(LineDiffItem(content: initialLine!, type: .unchanged))
            i += 1
            j += 1
        } else {
            // Check for potential insertions/deletions
            let lookAheadLimit = 5 // Look ahead a few lines to find a common match

            var foundMatch = false
            
            // Check if current line exists later in initial (deletion)
            if let current = currentLine, let nextInitialMatchIndex = initialLines[i..<min(i + lookAheadLimit, initialLines.count)].firstIndex(of: current) {
                // Deletions happened before the match
                for k in i..<nextInitialMatchIndex {
                    diff.append(LineDiffItem(content: initialLines[k], type: .deletion))
                }
                i = nextInitialMatchIndex
                
                // Now the lines match, treat as unchanged
                diff.append(LineDiffItem(content: current, type: .unchanged))
                i += 1
                j += 1
                foundMatch = true
            }
            
            // Check if initial line exists later in current (insertion)
            else if let initial = initialLine, let nextCurrentMatchIndex = currentLines[j..<min(j + lookAheadLimit, currentLines.count)].firstIndex(of: initial) {
                // Insertions happened before the match
                for k in j..<nextCurrentMatchIndex {
                    diff.append(LineDiffItem(content: currentLines[k], type: .insertion))
                }
                j = nextCurrentMatchIndex
                
                // Now the lines match, treat as unchanged
                diff.append(LineDiffItem(content: initial, type: .unchanged))
                i += 1
                j += 1
                foundMatch = true
            }

            if !foundMatch {
                // No match found in lookahead, assume simple mismatch
                if initialLine != nil && (initialLine != currentLine || currentLine == nil) {
                    diff.append(LineDiffItem(content: initialLine!, type: .deletion))
                    i += 1
                }
                if currentLine != nil {
                    diff.append(LineDiffItem(content: currentLine!, type: .insertion))
                    j += 1
                }
            }
        }
    }
    
    return diff
}


// MARK: - 3. Custom Editable Input View (UITextView Wrapper)

/// A UIViewRepresentable wrapper for UITextView that only styles insertions (green)
/// to ensure glitch-free editing. Deletion styling is handled by the read-only output view.
struct DiffingUITextView: UIViewRepresentable {
    let initialText: String
    @Binding var currentText: String
    var isHighlightingEnabled: Bool = true
    
    // MARK: Coordinator
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: DiffingUITextView

        init(_ parent: DiffingUITextView) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            // Update the source of truth first
            parent.currentText = textView.text
            
            // Re-apply the attributed text immediately
            parent.applyAttributedText(to: textView)
        }
    }
    
    // MARK: UIViewRepresentable Methods
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = UIFont.preferredFont(forTextStyle: .body)
        textView.isEditable = true
        textView.isScrollEnabled = true
        textView.autocapitalizationType = .sentences
        textView.autocorrectionType = .no
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 5, bottom: 8, right: 5)
        
        textView.text = currentText
        applyAttributedText(to: textView)
        
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != currentText {
             uiView.text = currentText
        }
        applyAttributedText(to: uiView)
    }
    
    // MARK: Attributed Text Helper (Input Styling Logic)
    
    /// Calculates the diff (character-based for styling) and applies styling only for insertions.
    func applyAttributedText(to textView: UITextView) {
        // Use character-based diff for precision coloring
        let diffItems = calculateDiff(initial: initialText, current: currentText)
        let attributedString = NSMutableAttributedString()
        
        let originalSelectedRange = textView.selectedRange

        for item in diffItems {
            // Skip deletion items to keep text length and cursor aligned for editing
            guard item.type != .deletion else { continue }
            
            var attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.preferredFont(forTextStyle: .body)
            ]
            
            switch item.type {
            case .insertion:
                attributes[.backgroundColor] = isHighlightingEnabled ? UIColor(Color.green.opacity(0.3)) : .clear
                attributes[.foregroundColor] = UIColor.black
            case .unchanged:
                attributes[.foregroundColor] = UIColor.label
                attributes[.backgroundColor] = UIColor.clear
            case .deletion:
                break
            case .modified:
                break
            }
            
            let chunk = NSAttributedString(string: item.content, attributes: attributes)
            attributedString.append(chunk)
        }
        
        // Apply the new attributed string and restore the cursor position
        textView.attributedText = attributedString
        if originalSelectedRange.location <= attributedString.length {
            textView.selectedRange = originalSelectedRange
        }
    }
}

// MARK: - 4. GitHub-Style Read-Only Diff Display

/// A SwiftUI view that renders the full line-based diff result, including the + and - badges.
struct FullDiffDisplay: View {
    let initialText: String
    let currentText: String
    
    private var diffItems: [LineDiffItem] {
        calculateLineDiff(initial: initialText, current: currentText)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(diffItems) { item in
                    HStack(spacing: 8) {
                        // Badge Column
                        Text(item.badge)
                            .font(.system(.body, design: .monospaced))
                            .fontWeight(.bold)
                            .frame(width: 12)
                            .foregroundColor(item.type == .insertion ? .green : (item.type == .deletion ? .red : .gray))
                        
                        // Content Column
                        Text(item.content)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 2)
                    .background(backgroundColor(for: item.type))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 300)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
        )
    }
    
    private func backgroundColor(for type: ChangeType) -> Color {
        switch type {
        case .insertion: return Color.green.opacity(0.1)
        case .deletion: return Color.red.opacity(0.1)
        case .unchanged, .modified: return Color.clear
        }
    }
}

