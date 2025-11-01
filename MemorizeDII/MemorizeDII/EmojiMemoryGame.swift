//
//  EmojiMemoryGame.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 15/10/2568 BE.
//

import SwiftUI

// Theme (ชื่อ, อีโมจิ, จำนวนคู่, สี)
struct Theme {
    let name: String
    let emojis: [String]
    let numberOfPairs: Int
    let color: Color
}

final class EmojiMemoryGame: ObservableObject {
    // ธีมอย่างน้อย 6 แบบ (สุ่ม emoji ตอนสร้างเกม)
    private static let allThemes: [Theme] = [
        Theme(name: "Plants",
              emojis: ["🌲","🌻","🌿","🌵","🌳","🌱","🍀","🌾","🌷","🌼","🌺"],
              numberOfPairs: 6,
              color: .green),
        Theme(name: "Weather",
              emojis: ["☀️","🌤️","🌪️","🌦️","🌧️","⛈️","🌈","🌫️","❄️","🌨️","🌩️"],
              numberOfPairs: 8,
              color: .blue),
        Theme(name: "Vehicles",
              emojis: ["🚗","🚕","🚌","🏎️","🚓","🚑","🛻","🚚","🚜","🚒","🚐","🚂","✈️","🚲"],
              numberOfPairs: 10,
              color: .orange),
        Theme(name: "Sports",
              emojis: ["⚽️","🏀","🏈","⚾️","🎾","🏐","🏉","🥎","🏓","🏸","🥊","⛳️","🥋","⛸️"],
              numberOfPairs: 7,
              color: .pink),
        Theme(name: "Animals",
              emojis: ["🐶","🐱","🐭","🐹","🐰","🦊","🐻","🐼","🐨","🐯","🦁","🐷","🐸","🐵"],
              numberOfPairs: 9,
              color: .purple),
        Theme(name: "Foods",
              emojis: ["🍎","🍊","🍌","🍉","🍇","🍓","🫐","🍒","🍑","🍍","🥝","🥑","🍔","🍕","🍣"],
              numberOfPairs: 8,
              color: .red)
    ]
    
    // ธีมปัจจุบัน
    @Published private(set) var theme: Theme
    
    // Model
    @Published private var model: MemoryGame<String>
    
    var cards: [MemoryGame<String>.Card] { model.cards }
    var score: Int { model.score }
    var themeColor: Color { theme.color }
    var themeName: String { theme.name }
    
    // สร้างเกมจากธีม (สุ่ม emoji ไม่จำกัดแค่ตัวแรก ๆ)
    private static func makeGame(from theme: Theme) -> MemoryGame<String> {
        let shuffled = theme.emojis.shuffled()
        let pairs = min(theme.numberOfPairs, shuffled.count)
        return MemoryGame<String>(numberOfPairs: pairs) { index in
            shuffled[index]
        }
    }
    
    // เริ่มด้วยธีมสุ่ม
    init() {
        let randomTheme = EmojiMemoryGame.allThemes.randomElement()!
        self.theme = randomTheme
        self.model = EmojiMemoryGame.makeGame(from: randomTheme)
    }
    
    // Intent: ผู้ใช้เลือกการ์ด
    func choose(_ card: MemoryGame<String>.Card) {
        model.choose(card)
        objectWillChange.send()
    }
    
    // Intent: เกมใหม่ (ต้องสุ่มธีม)
    func newGameRandom() {
        let newTheme = EmojiMemoryGame.allThemes.randomElement()!
        theme = newTheme
        model = EmojiMemoryGame.makeGame(from: newTheme)
    }
    
    // Intent: เลือกธีมตรงๆจากปุ่มล่าง (ถือว่าเริ่มเกมใหม่)
    func start(themeIndex: Int) {
        let t = EmojiMemoryGame.allThemes[themeIndex % EmojiMemoryGame.allThemes.count]
        theme = t
        model = EmojiMemoryGame.makeGame(from: t)
    }
    
    // สำหรับแสดงปุ่มธีมใน View
    var themesForUI: [(symbol: String, title: String, color: Color, index: Int)] {
        [
            ("leaf.fill", "Plants", .green, 0),
            ("cloud.sun.fill", "Weather", .blue, 1),
            ("car.fill", "Vehicles", .orange, 2),
            ("sportscourt.fill", "Sports", .pink, 3),
            ("tortoise.fill", "Animals", .purple, 4),
            ("fork.knife", "Foods", .red, 5)
        ]
    }
}
