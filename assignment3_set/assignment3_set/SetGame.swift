//
//  SetGame.swift
//  assignment3_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import Foundation

struct SetGame {

    struct Card: Identifiable, Equatable {
        let id: UUID = UUID()
        let number: Number        // 1,2,3
        let shape: ShapeKind      // diamond, oval, triangle
        let shading: Shading      // solid, striped, open
        let color: CardColor      // red, green, blue

        // สถานะบนโต๊ะ
        var isSelected = false
        var isMatched: Bool? = nil   // nil = ยังไม่ตัดสิน, true/false = ตัดสินแล้ว
    }

    enum Number: Int, CaseIterable { case one = 1, two, three }
    enum ShapeKind: CaseIterable { case diamond, oval, triangle }
    enum Shading: CaseIterable { case solid, striped, open }
    enum CardColor: CaseIterable { case red, green, blue }

    // MARK: - Game State
    private(set) var deck: [Card] = []
    private(set) var table: [Card] = []

    var canDealMore: Bool { !deck.isEmpty }
    var selectedCards: [Card] { table.filter { $0.isSelected } }

    // MARK: - Init
    init() { newGame() }

    // MARK: - Intents
    mutating func newGame() {
        deck = []
        table = []
        // สร้างการ์ด 3^4 = 81 ใบ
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
        deal(12) // แจกเริ่มต้น 12 ใบ
    }

    mutating func deal3MoreOrReplaceIfMatched() {
        if selectedCards.count == 3, isSet(selectedCards) {
            replaceMatchedTriple()
        } else {
            deal(3)
        }
    }

    mutating func select(_ card: Card) {
        guard let idx = table.firstIndex(of: card) else { return }

        // ถ้ามี 3 ใบบนโต๊ะที่ถูกตัดสินแล้ว
        if selectedCards.count == 3 {
            if let matched = selectedCards.first?.isMatched, matched {
                // แตะนอกชุด -> แทนที่ 3 ใบ แล้วเลือกใบที่แตะ
                if !selectedCards.contains(card) {
                    replaceMatchedTriple()
                    toggleSelect(at: idx)
                } else {
                    // แตะใบในชุด -> ยกเลิกการเลือกทั้งหมด
                    clearSelectionAndJudgement()
                }
            } else {
                // 3 ใบแต่ไม่ใช่ชุด -> ล้างเลือก แล้วเลือกใบใหม่
                clearSelectionAndJudgement()
                toggleSelect(at: idx)
            }
            return
        }

        // กรณีเลือกยังไม่ครบ 3
        toggleSelect(at: idx)

        if selectedCards.count == 3 {
            let ok = isSet(selectedCards)
            markSelected(asMatched: ok)
        }
    }

    // MARK: - Private helpers
    private mutating func deal(_ n: Int) {
        guard !deck.isEmpty else { return }
        let k = min(n, deck.count)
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

    private mutating func replaceMatchedTriple() {
        guard selectedCards.count == 3 else { return }
        let indices = table.indices.filter { table[$0].isSelected }
        for i in indices {
            if let newCard = deck.first {
                table[i] = newCard
                deck.removeFirst()
                table[i].isSelected = false
                table[i].isMatched = nil
            }
        }
        if deck.isEmpty {
            for i in indices.sorted(by: >) {
                table.remove(at: i)
            }
        }
    }

    // กติกา "Set": ทุกคุณลักษณะต้อง "เหมือนหมด" หรือ "ต่างหมด"
    private func isSet(_ cards: [Card]) -> Bool {
        guard cards.count == 3 else { return false }
        func ok<T: Hashable>(_ keyPath: KeyPath<Card, T>) -> Bool {
            let values = Set(cards.map { $0[keyPath: keyPath] })
            return values.count == 1 || values.count == 3
        }
        return ok(\.number) && ok(\.shape) && ok(\.shading) && ok(\.color)
    }

    // MARK: - Hint support
    /// หาเซ็ตแรกที่มีอยู่บนโต๊ะ (ถ้ามี) คืน id ของ 3 ใบ
    func hintSetIDs() -> [UUID]? {
        let n = table.count
        guard n >= 3 else { return nil }
        for i in 0..<(n-2) {
            for j in (i+1)..<(n-1) {
                for k in (j+1)..<n {
                    let pick = [table[i], table[j], table[k]]
                    if isSet(pick) {
                        return pick.map { $0.id }
                    }
                }
            }
        }
        return nil
    }
}
