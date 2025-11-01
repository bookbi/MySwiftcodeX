//
//  SetGameViewModel.swift
//  assignment4_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import SwiftUI
import Combine

final class SetGameViewModel: ObservableObject {
    @Published private var game = SetGame()

    // ---- Timer ----
    @Published private var elapsedSec: Int = 0
    private var timerCancellable: AnyCancellable?
    var timeText: String {            // mm:ss
        let m = elapsedSec / 60
        let s = elapsedSec % 60
        return String(format: "%02d:%02d", m, s)
    }
    private func startTimer() {
        stopTimer()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.elapsedSec += 1 }
    }
    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }
    private func resetTimer() { elapsedSec = 0 }

    // ---- Hint state ----
    @Published var hinted: Set<UUID> = []
    @Published var hintLeft: Int = 3

    // expose
    var deck: [SetGame.Card] { game.deck }
    var table: [SetGame.Card] { game.table }
    var discard: [SetGame.Card] { game.discard }
    var canDealMore: Bool { game.canDealMore }

    init() {
        startTimer()
    }

    // intents
    func select(_ card: SetGame.Card) { game.select(card) }

    @discardableResult
    func tapDeck() -> (replacedIndices: [Int], dealtCards: [SetGame.Card]) {
        let r = game.tapDeck()
        objectWillChange.send()
        return r
    }

    func shuffle() { game.shuffleOnTable() }

    func newGame() {
        game.newGame()
        hintLeft = 3
        hinted = []
        resetTimer()
        startTimer()
    }

    func hint() {
        guard hintLeft > 0 else { return }
        hintLeft -= 1
        if let ids = game.hintSetIDs() {
            hinted = Set(ids)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
                self?.hinted = []
            }
        }
    }
}
