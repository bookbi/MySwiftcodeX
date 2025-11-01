//
//  ContentView.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 15/10/2568 BE.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: EmojiMemoryGame
    
    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                // หัวข้อ + ชื่อธีม + คะแนน + ปุ่ม New Game (สุ่มธีม)
                header
                
                // กระดานการ์ด
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 65))], spacing: 10) {
                    ForEach(viewModel.cards) { card in
                        CardView(content: card.content,
                                 isFaceUp: card.isFaceUp,
                                 isMatched: card.isMatched,
                                 tint: viewModel.themeColor)
                        .aspectRatio(2/3, contentMode: .fit)
                        .onTapGesture { viewModel.choose(card) }
                    }
                }
                .padding(.horizontal, 16)
                
                Spacer(minLength: 0)
            }
        }
        // แถบล่างลิควิด รวมปุ่มธีมเป็นก้อนเดียว
        .safeAreaInset(edge: .bottom) {
            ThemeBar {
                ForEach(Array(viewModel.themesForUI.enumerated()), id: \.offset) { _, item in
                    ThemeBarItem(symbol: item.symbol, title: item.title, tint: item.color) {
                        viewModel.start(themeIndex: item.index)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }
    
    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Memorize!")
                    .font(.largeTitle).bold()
                Text(viewModel.themeName)
                    .font(.headline)
                    .foregroundStyle(viewModel.themeColor)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                Button {
                    viewModel.newGameRandom()   // เริ่มเกมใหม่ + สุ่มธีม
                } label: {
                    Label("New Game", systemImage: "shuffle")
                        .font(.subheadline)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Liquid Bottom Bar
struct ThemeBar<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        HStack(spacing: 0) { content }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(.secondary.opacity(0.25), lineWidth: 1))
            .shadow(radius: 6, y: 2)
    }
}

struct ThemeBarItem: View {
    let symbol: String
    let title: String
    let tint: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .imageScale(.large)
                    .font(.system(size: 22))
                Text(title).font(.caption)
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Card View
struct CardView: View {
    let content: String
    let isFaceUp: Bool
    let isMatched: Bool
    let tint: Color
    
    var body: some View {
        ZStack {
            let shape = RoundedRectangle(cornerRadius: 14)
            if isMatched {
                shape.opacity(0) // หายไปเมื่อจับคู่แล้ว
            } else if isFaceUp {
                shape.fill(.white)
                shape.strokeBorder(tint, lineWidth: 6)
                Text(content)
                    .font(.largeTitle)
            } else {
                shape.fill(tint)
                shape.strokeBorder(tint, lineWidth: 6)
            }
        }
        .animation(.default, value: isFaceUp)
        .animation(.easeInOut(duration: 0.15), value: isMatched)
    }
}

#Preview {
    ContentView(viewModel: EmojiMemoryGame())
}
