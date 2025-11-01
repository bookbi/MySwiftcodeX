//
//  assignment3_setApp.swift
//  assignment3_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var vm: SetGameViewModel

    init(vm: SetGameViewModel = SetGameViewModel()) {
        _vm = StateObject(wrappedValue: vm)
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 16) {
                // Title
                Text("SET")
                    .font(.system(size: 44, weight: .heavy, design: .default))
                    .kerning(1.5)
                    .padding(.top, 8)

                // HUD
                HStack {
                    hudLabel(title: "TIME:", value: vm.timeText)   // ← ใช้เวลาแบบจริงจาก VM
                    Spacer(minLength: 32)
                    hudLabel(title: "MATCH:", value: "0/27")
                }
                .padding(.horizontal, 22)
                .padding(.top, 4)

                // Cards Grid: 4 คอลัมน์
                ScrollView {
                    let spacing: CGFloat = 14
                    let columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: 4)

                    LazyVGrid(columns: columns, spacing: spacing) {
                        ForEach(vm.cardsOnTable) { card in
                            CardView(card: card)
                                .aspectRatio(2/3, contentMode: .fit)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(.orange, lineWidth: vm.hinted.contains(card.id) ? 4 : 0)
                                )
                                .animation(.easeInOut(duration: 0.2), value: vm.hinted)
                                .onTapGesture { vm.select(card) }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }

                // Bottom Buttons
                HStack(spacing: 18) {
                    Button { vm.newGame() } label: {
                        bottomButtonLabel(system: "clock.arrow.circlepath", text: "RESET")
                    }
                    .buttonStyle(SoftCapsule(color: .orange))

                    Button { vm.hint() } label: {
                        bottomButtonLabel(system: "info.circle", text: "HINT (\(vm.hintLeft))")
                    }
                    .buttonStyle(SoftCapsule(color: Color(.systemBlue)))

                    Button { vm.deal3() } label: {
                        bottomButtonLabel(system: "plus.rectangle.on.rectangle", text: "MORE!")
                    }
                    .buttonStyle(SoftCapsule(color: Color(.systemGray)))
                    .opacity(vm.canDealMore ? 1.0 : 0.4)
                    .disabled(!vm.canDealMore)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 6)
            }
            .padding(.bottom, 8)
            .safeAreaPadding(.bottom, 6)
        }
    }

    // MARK: - Helpers
    private func hudLabel(title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(.title3, design: .monospaced))
                .fontWeight(.bold)
            Text(value)
                .font(.system(.title3, design: .monospaced))
        }
    }

    private func bottomButtonLabel(system: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: system)
                .font(.system(size: 17, weight: .semibold))
            Text(text)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .textCase(.uppercase)
        }
        .foregroundStyle(.white)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Button Style
struct SoftCapsule: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(color)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(.black.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: .black.opacity(configuration.isPressed ? 0.05 : 0.12),
                    radius: configuration.isPressed ? 2 : 4,
                    x: 0, y: configuration.isPressed ? 1 : 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Card View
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

// MARK: - Shapes
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}
