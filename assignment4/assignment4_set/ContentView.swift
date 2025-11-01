//
//  assignment4_setApp.swift
//  assignment4_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var vm = SetGameViewModel()
    @Namespace private var dealingNS

    @State private var matchedCount: Int = 0

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 12) {
                // Title
                Text("SET")
                    .font(.system(size: 44, weight: .heavy))
                    .kerning(1.5)
                    .padding(.top, 6)

                // HUD
                HStack {
                    hudLabel(title: "TIME:", value: vm.timeText)
                    Spacer(minLength: 32)
                    hudLabel(title: "MATCH:", value: "\(matchedCount)/27")
                }
                .padding(.horizontal, 22)
                .padding(.top, 2)

                // Deck / Discard
                HStack {
                    deckView
                    Spacer()
                    discardView
                }
                .padding(.horizontal, 22)

                // Grid 4 คอลัมน์
                ScrollView {
                    let spacing: CGFloat = 14
                    let columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: 4)

                    LazyVGrid(columns: columns, spacing: spacing) {
                        ForEach(vm.table, id: \.id) { card in
                            CardView(card: card)
                                .matchedGeometryEffect(id: card.id, in: dealingNS)
                                .aspectRatio(2/3, contentMode: .fit)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(.orange, lineWidth: vm.hinted.contains(card.id) ? 4 : 0)
                                )
                                .scaleEffect(scaleFor(card))
                                .rotationEffect(mismatchRotationFor(card))
                                .animation(Animation.easeInOut(duration: 0.25), value: vm.hinted)
                                .onTapGesture { withAnimation { vm.select(card) } }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 2)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: vm.table)
                }

                // Bottom buttons (Reset / Hint / Shuffle)
                HStack(spacing: 12) {
                    Button {
                        withAnimation(.spring) {
                            vm.newGame()
                            matchedCount = 0
                        }
                    } label: { bottomButtonLabel(system: "clock.arrow.circlepath", text: "RESET") }
                    .buttonStyle(SoftCapsule(color: .orange))

                    Button { vm.hint() } label: {
                        bottomButtonLabel(system: "info.circle", text: "HINT (\(vm.hintLeft))")
                    }
                    .buttonStyle(SoftCapsule(color: Color(.systemBlue)))

                    Button {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            vm.shuffle()
                        }
                    } label: { bottomButtonLabel(system: "shuffle", text: "SHUFFLE") }
                    .buttonStyle(SoftCapsule(color: Color(.systemGray)))
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 6)
            }
            .padding(.bottom, 6)
        }
    }

    // MARK: - Deck / Discard Views
    private var deckView: some View {
        ZStack {
            ForEach(Array(vm.deck.prefix(3).enumerated()), id: \.element.id) { (i, card) in
                CardBack()
                    .matchedGeometryEffect(id: card.id, in: dealingNS)
                    .aspectRatio(2/3, contentMode: .fit)
                    .offset(x: CGFloat(i) * 2, y: CGFloat(i) * -2)
                    .shadow(radius: 1, y: 1)
            }
        }
        .frame(width: 60, height: 90)
        .onTapGesture {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                _ = vm.tapDeck()
            }
        }
        .overlay(alignment: .bottom) {
            Text("\(vm.deck.count)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .accessibilityLabel("Deck, \(vm.deck.count) cards")
    }

    private var discardView: some View {
        ZStack {
            if let top = vm.discard.last {
                CardView(card: top)
                    .matchedGeometryEffect(id: top.id, in: dealingNS)
                    .aspectRatio(2/3, contentMode: .fit)
                    .shadow(radius: 1, y: 1)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6]))
                    .foregroundStyle(.gray.opacity(0.5))
                    .overlay(Text("Discard").font(.caption))
            }
        }
        .frame(width: 60, height: 90)
        .overlay(alignment: .bottom) {
            Text("\(vm.discard.count)")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .accessibilityLabel("Discard, \(vm.discard.count) cards")
    }

    // MARK: - Match/Mismatch effects
    private func scaleFor(_ card: SetGame.Card) -> CGFloat {
        if card.isSelected, card.isMatched == true { return 1.06 }
        return 1.0
    }
    private func mismatchRotationFor(_ card: SetGame.Card) -> Angle {
        if card.isSelected, card.isMatched == false { return Angle(degrees: -6) }
        return .degrees(0)
    }

    // MARK: - HUD / Buttons
    private func hudLabel(title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Text(title).font(.system(.title3, design: .monospaced)).bold()
            Text(value).font(.system(.title3, design: .monospaced))
        }
    }

    private func bottomButtonLabel(system: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: system).font(.system(size: 17, weight: .semibold))
            Text(text)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .textCase(.uppercase)
        }
        .foregroundStyle(.white)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - CardView (หน้าไพ่)
struct CardView: View {
    let card: SetGame.Card

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14).fill(.white)

            GeometryReader { geo in
                VStack(spacing: geo.size.height * 0.06) {
                    ForEach(0..<card.number.rawValue, id: \.self) { _ in
                        symbol.frame(height: geo.size.height * 0.18)
                    }
                }
                .padding(.vertical, geo.size.height * 0.14)
                .padding(.horizontal, geo.size.width * 0.12)
            }

            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: borderWidth)
        }
        .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
    }

    @ViewBuilder private var symbol: some View {
        switch card.shape {
        case .diamond: baseSymbol(Diamond())
        case .oval:    baseSymbol(Capsule())
        case .triangle:baseSymbol(Triangle())
        }
    }

    @ViewBuilder
    private func baseSymbol<S: Shape>(_ shape: S) -> some View {
        switch card.shading {
        case .solid:
            shape.fill(cardColor)
        case .striped:
            shape.fill(cardColor.opacity(0.35))
                .overlay(shape.stroke(cardColor, lineWidth: 2))
        case .open:
            shape.stroke(cardColor, lineWidth: 2.5)
        }
    }

    private var cardColor: Color {
        switch card.color {
        case .red:   return Color(red: 0.96, green: 0.26, blue: 0.33)
        case .green: return Color(red: 0.20, green: 0.70, blue: 0.35)
        case .blue:  return Color(red: 0.21, green: 0.49, blue: 0.99)
        }
    }

    private var borderColor: Color {
        if let m = card.isMatched { return m ? .green : .red }
        return card.isSelected ? .yellow : .black
    }
    private var borderWidth: CGFloat {
        if let _ = card.isMatched { return 4.0 }
        return card.isSelected ? 4.0 : 2.0
    }
}

// MARK: - Card Back
struct CardBack: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14).fill(Color(.systemGray5))
            RoundedRectangle(cornerRadius: 14).stroke(.black, lineWidth: 2)
            Circle().stroke(.black.opacity(0.3), lineWidth: 2)
                .frame(width: 22, height: 22)
        }
    }
}

// MARK: - Button Style
struct SoftCapsule: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 16).fill(color))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.black.opacity(0.1), lineWidth: 1))
            .shadow(color: .black.opacity(configuration.isPressed ? 0.05 : 0.12),
                    radius: configuration.isPressed ? 2 : 4,
                    x: 0, y: configuration.isPressed ? 1 : 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Preview
#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.colorScheme, .light)
            .previewDisplayName("Animated Set")
    }
}
#endif
