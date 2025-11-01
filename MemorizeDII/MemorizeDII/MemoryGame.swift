//
//  MemoryGame.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 15/10/2568 BE.
//

import Foundation

struct MemoryGame<CardContent: Equatable> {
    private(set) var cards: [Card]
    private(set) var score: Int = 0
    
    private var indexOfTheOneAndOnlyFaceUpCard: Int?
    
    mutating func choose(_ card: Card) {
        guard let chosenIndex = cards.firstIndex(where: { $0.id == card.id }),
              !cards[chosenIndex].isFaceUp,
              !cards[chosenIndex].isMatched else { return }
        
        if let potentialMatchIndex = indexOfTheOneAndOnlyFaceUpCard {
            // เปิดใบที่สอง
            if cards[chosenIndex].content == cards[potentialMatchIndex].content {
                // match
                cards[chosenIndex].isMatched = true
                cards[potentialMatchIndex].isMatched = true
                score += 2
            } else {
                // mismatch (Assignment 2: -1 ทันที)
                score -= 1
            }
            cards[chosenIndex].isFaceUp = true
            indexOfTheOneAndOnlyFaceUpCard = nil
            
            // ถ้าไม่ match ให้คว่ำทั้งคู่ทันที (เวอร์ชันง่ายสำหรับงานนี้)
//            if !(cards[chosenIndex].isMatched && cards[potentialMatchIndex].isMatched) {
//                cards[chosenIndex].isFaceUp = false
//                cards[potentialMatchIndex].isFaceUp = false
//            }
        } else {
            // เปิดใบแรก
            for index in cards.indices {
                cards[index].isFaceUp = false
            }
            cards[chosenIndex].isFaceUp = true
            indexOfTheOneAndOnlyFaceUpCard = chosenIndex
        }
    }
    
    mutating func shuffle() {
        cards.shuffle()
    }
    
    init(numberOfPairs: Int, makeContent: (Int) -> CardContent) {
        cards = []
        // สร้างคู่การ์ด
        for pairIndex in 0..<max(0, numberOfPairs) {
            let content = makeContent(pairIndex)
            cards.append(Card(content: content, id: pairIndex*2))
            cards.append(Card(content: content, id: pairIndex*2+1))
        }
        cards.shuffle()
    }
    
    struct Card: Identifiable {
        let content: CardContent
        var isFaceUp = false
        var isMatched = false
        let id: Int
    }
}

