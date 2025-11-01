//
//  ThemeChooserView.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

// MARK: - Theme Chooser View
struct ThemeChooserView: View {
    @EnvironmentObject private var store: ThemeStore
    @State private var showingEditor = false
    @State private var editingTheme = Theme(
        name: "New Theme",
        emojis: [],
        numberOfPairs: 4,
        color: .blue
    )
    @State private var isNewTheme = true
    
    var body: some View {
        List {
            ForEach(store.themes) { theme in
                NavigationLink {
                    MemorizeGameView(viewModel: MemorizeGameViewModel(theme: theme))
                        .navigationTitle(theme.name)
                } label: {
                    ThemeRowView(theme: theme)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        if let index = store.themes.firstIndex(where: { $0.id == theme.id }) {
                            store.delete(at: IndexSet(integer: index))
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading, allowsFullSwipe: false) {
                    Button {
                        editTheme(theme)
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.blue)
                }
                .contextMenu {
                    Button {
                        editTheme(theme)
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                }
            }
            .onDelete { offsets in
                store.delete(at: offsets)
            }
            
            Section {
                Button {
                    createNewTheme()
                } label: {
                    Label("Add Theme", systemImage: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle("Memorize Themes")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton()
            }
        }
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                ThemeEditorView(theme: $editingTheme) {
                    saveTheme()
                } onCancel: {
                    showingEditor = false
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func editTheme(_ theme: Theme) {
        editingTheme = theme
        isNewTheme = false
        showingEditor = true
    }
    
    private func createNewTheme() {
        editingTheme = Theme(
            name: "New Theme",
            emojis: [],
            numberOfPairs: 4,
            color: .blue
        )
        isNewTheme = true
        showingEditor = true
    }
    
    private func saveTheme() {
        if isNewTheme {
            store.add(editingTheme)
        } else {
            store.update(editingTheme)
        }
        showingEditor = false
    }
}

// MARK: - Theme Row View
struct ThemeRowView: View {
    let theme: Theme
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(theme.color.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(theme.name)
                    .font(.headline)
                
                HStack(spacing: 6) {
                    Text("\(theme.numberOfPairs) pairs")
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .foregroundStyle(.tertiary)
                    
                    Text(theme.sample)
                        .lineLimit(1)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
                .font(.caption)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        ThemeChooserView()
            .environmentObject(ThemeStore())
    }
}
