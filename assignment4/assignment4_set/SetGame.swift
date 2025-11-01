//
//  SetGame.swift
//  assignment4_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import Foundation

struct SetGame {
    // MARK: - Card
    struct Card: Identifiable, Equatable, Hashable {
        let id: UUID = UUID()
        let number: Number        // 1,2,3
        let shape: ShapeKind      // diamond, oval, triangle
        let shading: Shading      // solid, striped, open
        let color: CardColor      // red, green, blue

        // UI state
        var isSelected = false
        var isMatched: Bool? = nil // nil=unknown, true/false=judged
    }

    enum Number: Int, CaseIterable { case one = 1, two, three }
    enum ShapeKind: CaseIterable { case diamond, oval, triangle }
    enum Shading: CaseIterable { case solid, striped, open }
    enum CardColor: CaseIterable { case red, green, blue }

    // MARK: - Game State
    private(set) var deck: [Card] = []      // face-down pile
    private(set) var table: [Card] = []     // in play (face-up)
    private(set) var discard: [Card] = []   // matched, face-up pile

    var canDealMore: Bool { !deck.isEmpty }
    var selectedCards: [Card] { table.filter { $0.isSelected } }

    // MARK: - Init
    init() { newGame() }

    // MARK: - Intents (pure)
    mutating func newGame() {
        deck.removeAll(); table.removeAll(); discard.removeAll()

        // สร้างไพ่ 3^4 = 81 ใบ
        for n in Number.allCases {
            for s in ShapeKind.allCases {
                for sh in Shading.allCases {
                    for c in CardColor.allCases {
                        deck.append(Card(number: n, shape: s, shading: sh, color: c))
                    }
                }
            }
        }
        deck.shuffle()
        // แจก 12 ใบเริ่มต้น (ยังไม่ animate ที่ Model)
        dealFromDeck(count: 12)
    }

    mutating func select(_ card: Card) {
        guard let idx = table.firstIndex(of: card) else { return }

        // ถ้ามี 3 ใบที่ตัดสินแล้ว
        if selectedCards.count == 3 {
            if let matched = selectedCards.first?.isMatched {
                if matched {
                    // A4: แตะการ์ดที่เป็นหนึ่งในชุด → discard ทันที (ไม่แทนที่ที่นี่)
                    if selectedCards.contains(card) { discardSelectedMatched() }
                    else { // แตะนอกชุด → discard แล้วเลือกใบใหม่
                        discardSelectedMatched()
                        toggleSelect(at: idx)
                    }
                } else {
                    // ไม่ใช่ชุด → เคลียร์เลือกแล้วเลือกใบที่แตะ
                    clearSelectionAndJudgement()
                    toggleSelect(at: idx)
                }
                return
            }
        }

        // ปกติ: toggle แล้วถ้าครบ 3 → ตัดสิน
        toggleSelect(at: idx)
        if selectedCards.count == 3 {
            let ok = isSet(selectedCards)
            markSelected(asMatched: ok)
        }
    }

    /// แตะสำรับ: ถ้าเลือกครบ 3 และเป็นชุด → ย้ายชุดไป discard และ "แทนที่" ด้วยไพ่ใหม่ 3 ใบ
    /// ถ้าไม่ใช่ชุด/ยังไม่ครบ → แจกเพิ่ม 3 ใบต่อท้าย
    mutating func tapDeck() -> (replacedIndices: [Int], dealtCards: [Card]) {
        var replaced: [Int] = []
        var dealt: [Card] = []

        if selectedCards.count == 3, selectedCards.allSatisfy({ $0.isMatched == true }) {
            // เก็บตำแหน่งของใบที่เลือก
            replaced = table.indices.filter { table[$0].isSelected }
            // ย้ายไป discard
            discardSelectedMatched()
            // แทนที่/หรือเพิ่มตามไพ่ที่เหลือในสำรับ
            let k = min(3, deck.count)
            for _ in 0..<k {
                if !replaced.isEmpty, let replaceIndex = replaced.first {
                    // ถ้า index นี้ถูกลบไปเพราะ discard → ตอนนี้ table.count ลดลง
                    // จึง append ตามปกติ (ตำแหน่งจริงไปผูกใน View/Animation)
                    let card = drawOne()
                    table.append(card); dealt.append(card)
                    replaced.removeFirst()
                } else {
                    let card = drawOne()
                    table.append(card); dealt.append(card)
                }
            }
        } else {
            let k = min(3, deck.count)
            for _ in 0..<k {
                let card = drawOne()
                table.append(card); dealt.append(card)
            }
        }
        return (replaced, dealt)
    }

    mutating func shuffleOnTable() {
        // สับเฉพาะไพ่ที่อยู่บนโต๊ะ (ยังไม่ discard)
        table.shuffle()
    }

    // MARK: - Private helpers
    @discardableResult
    private mutating func drawOne() -> Card {
        let c = deck.removeFirst()
        return c
    }

    private mutating func dealFromDeck(count: Int) {
        let k = min(count, deck.count)
        table.append(contentsOf: deck.prefix(k))
        deck.removeFirst(k)
    }

    private mutating func toggleSelect(at index: Int) {
        table[index].isSelected.toggle()
        table[index].isMatched = nil
    }

    private mutating func clearSelectionAndJudgement() {
        for i in table.indices where table[i].isSelected {
            table[i].isSelected = false
            table[i].isMatched = nil
        }
    }

    private mutating func markSelected(asMatched matched: Bool) {
        for i in table.indices where table[i].isSelected {
            table[i].isMatched = matched
        }
    }

    private mutating func discardSelectedMatched() {
        let idxs = table.indices.filter { table[$0].isSelected && table[$0].isMatched == true }
        let removed = idxs.sorted(by: >).map { table.remove(at: $0) }
        discard.append(contentsOf: removed.reversed()) // คงลำดับที่เลือก
    }

    // "Set": ทุกคุณลักษณะต้อง "เหมือนหมด" หรือ "ต่างหมด"
    private func isSet(_ cards: [Card]) -> Bool {
        guard cards.count == 3 else { return false }
        func ok<T: Hashable>(_ key: KeyPath<Card,T>) -> Bool {
            let s = Set(cards.map { $0[keyPath: key] })
            return s.count == 1 || s.count == 3
        }
        return ok(\.number) && ok(\.shape) && ok(\.shading) && ok(\.color)
    }

    // Hint
    func hintSetIDs() -> [UUID]? {
        let n = table.count
        guard n >= 3 else { return nil }
        for i in 0..<(n-2) {
            for j in (i+1)..<(n-1) {
                for k in (j+1)..<n {
                    let pick = [table[i], table[j], table[k]]
                    if isSet(pick) { return pick.map { $0.id } }
                }
            }
        }
        return nil
    }
}
