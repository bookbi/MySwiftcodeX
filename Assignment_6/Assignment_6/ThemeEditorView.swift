//
//  ThemeEditorView.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

// MARK: - Theme Editor View (Form)
struct ThemeEditorView: View {
    @Binding var theme: Theme
    @State private var emojiInput = ""
    
    var onSave: () -> Void
    var onCancel: () -> Void
    
    private var isValid: Bool {
        !theme.name.trimmingCharacters(in: .whitespaces).isEmpty &&
        theme.emojis.count >= 2
    }
    
    var body: some View {
        Form {
            // MARK: - Basic Information Section
            Section("Basic Information") {
                TextField("Theme Name", text: $theme.name)
                    .textInputAutocapitalization(.words)
                
                Stepper(
                    "Number of Pairs: \(theme.numberOfPairs)",
                    value: $theme.numberOfPairs,
                    in: 2...max(2, theme.emojis.count)
                )
                
                ColorPicker("Theme Color", selection: Binding(
                    get: { theme.color.color },
                    set: { theme.color = RGBAColor($0) }
                ))
            }
            
            // MARK: - Emojis Section
            Section {
                HStack {
                    TextField("Add emojis (space-separated)", text: $emojiInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    
                    Button("Add") {
                        addEmojis()
                    }
                    .disabled(emojiInput.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                
                if theme.emojis.isEmpty {
                    Text("No emojis yet. Add some emojis above.")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))], spacing: 8) {
                        ForEach(theme.emojis, id: \.self) { emoji in
                            Text(emoji)
                                .font(.title2)
                                .padding(8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(.ultraThinMaterial)
                                )
                                .contextMenu {
                                    Button(role: .destructive) {
                                        removeEmoji(emoji)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            } header: {
                Text("Emojis")
            } footer: {
                Text("Tap and hold an emoji to delete it. You need at least 2 emojis.")
                    .font(.caption)
            }
        }
        .navigationTitle("Edit Theme")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    onCancel()
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    onSave()
                }
                .disabled(!isValid)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func addEmojis() {
        let trimmed = emojiInput.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        // Split by spaces and filter empty strings
        let newEmojis = trimmed
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }
        
        // Add new emojis
        theme.emojis.append(contentsOf: newEmojis)
        
        // Remove duplicates while preserving order
        var seen = Set<String>()
        theme.emojis = theme.emojis.filter { emoji in
            if seen.contains(emoji) {
                return false
            } else {
                seen.insert(emoji)
                return true
            }
        }
        
        // Adjust numberOfPairs if needed
        theme.numberOfPairs = min(theme.numberOfPairs, theme.emojis.count)
        
        // Clear input
        emojiInput = ""
    }
    
    private func removeEmoji(_ emoji: String) {
        theme.emojis.removeAll { $0 == emoji }
        
        // Adjust numberOfPairs if needed
        if theme.numberOfPairs > theme.emojis.count {
            theme.numberOfPairs = max(2, theme.emojis.count)
        }
    }
}

#Preview {
    NavigationStack {
        ThemeEditorView(
            theme: .constant(Theme(
                name: "Test Theme",
                emojis: ["🐶", "🐱", "🐭"],
                numberOfPairs: 3,
                color: .blue
            )),
            onSave: {},
            onCancel: {}
        )
    }
}
