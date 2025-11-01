//
//  ThemeStore.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI
import Combine

// MARK: - ThemeStore (ViewModel for Theme Chooser with Persistence)
final class ThemeStore: ObservableObject {
    @Published var themes: [Theme] = [] {
        didSet {
            save()
        }
    }
    
    private let storageKey = "Memorize.Themes.v1"
    
    init() {
        load()
    }
    
    // MARK: - CRUD Operations
    
    func add(_ theme: Theme) {
        themes.append(theme)
    }
    
    func update(_ theme: Theme) {
        if let index = themes.firstIndex(where: { $0.id == theme.id }) {
            themes[index] = theme
        }
    }
    
    func delete(at offsets: IndexSet) {
        themes.remove(atOffsets: offsets)
    }
    
    // MARK: - Persistence
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(themes) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Theme].self, from: data) {
            themes = decoded
        } else {
            // Default themes if no saved data
            themes = [
                Theme(
                    name: "Animals",
                    emojis: ["🐶", "🐱", "🐭", "🐹", "🐰", "🦊", "🐻", "🐼"],
                    numberOfPairs: 6,
                    color: .orange
                ),
                Theme(
                    name: "Faces",
                    emojis: ["😀", "😅", "😂", "🥲", "😍", "😎", "🤯", "🥳"],
                    numberOfPairs: 6,
                    color: .pink
                ),
                Theme(
                    name: "Fruits",
                    emojis: ["🍎", "🍌", "🍊", "🍇", "🍉", "🍍", "🥝", "🍓"],
                    numberOfPairs: 5,
                    color: .green
                ),
                Theme(
                    name: "Transport",
                    emojis: ["🚗", "🚲", "🛵", "🚂", "✈️", "🚀", "🚁", "⛵"],
                    numberOfPairs: 6,
                    color: .blue
                )
            ]
        }
    }
}
