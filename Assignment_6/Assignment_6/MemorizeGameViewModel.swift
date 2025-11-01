//
//  MemorizeGameViewModel.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI
import Combine

// MARK: - MemorizeGameViewModel
class MemorizeGameViewModel: ObservableObject {
    
    // ✅ Required by Assignment: ViewModel must have theme property
    // ✅ No other theme-related code should be in this ViewModel
    let theme: Theme
    
    @Published private var model: MemorizeGame<String>
    
    init(theme: Theme) {
        self.theme = theme
        self.model = MemorizeGameViewModel.createMemorizeGame(theme: theme)
    }
    
    private static func createMemorizeGame(theme: Theme) -> MemorizeGame<String> {
        let shuffledEmojis = theme.emojis.shuffled()
        let numberOfPairs = min(theme.numberOfPairs, shuffledEmojis.count)
        
        return MemorizeGame<String>(numberOfPairsOfCards: numberOfPairs) { pairIndex in
            shuffledEmojis[pairIndex]
        }
    }
    
    // MARK: - Access to the Model
    
    var cards: [MemorizeGame<String>.Card] {
        model.cards
    }
    
    var score: Int {
        model.score
    }
    
    // MARK: - Intents
    
    func choose(_ card: MemorizeGame<String>.Card) {
        model.choose(card)
    }
    
    func shuffle() {
        model.shuffle()
    }
    
    func newGame() {
        model = MemorizeGameViewModel.createMemorizeGame(theme: theme)
    }
}
