//
//  MemorizeGameView.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

// MARK: - MemorizeGameView
struct MemorizeGameView: View {
    @ObservedObject var viewModel: MemorizeGameViewModel
    
    private let aspectRatio: CGFloat = 2/3
    private let spacing: CGFloat = 4
    
    var body: some View {
        VStack(spacing: 0) {
            // Game Board
            gameBody
            
            // Bottom Controls
            HStack {
                scoreView
                Spacer()
                newGameButton
                Spacer()
                themeInfoView
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Game Board
    
    private var gameBody: some View {
        AspectVGrid(items: viewModel.cards, aspectRatio: aspectRatio) { card in
            CardView(card: card, color: viewModel.theme.color.color)
                .padding(spacing)
                .onTapGesture {
                    withAnimation {
                        viewModel.choose(card)
                    }
                }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Bottom Controls
    
    private var scoreView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Score")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(viewModel.score)")
                .font(.title2)
                .fontWeight(.bold)
        }
    }
    
    private var newGameButton: some View {
        Button {
            withAnimation {
                viewModel.newGame()
            }
        } label: {
            Label("New Game", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.borderedProminent)
        .tint(viewModel.theme.color.color)
    }
    
    private var themeInfoView: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(viewModel.theme.color.color)
                    .frame(width: 12, height: 12)
                Text(viewModel.theme.name)
                    .font(.caption)
            }
            Text("\(viewModel.theme.numberOfPairs) pairs")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - CardView
struct CardView: View {
    let card: MemorizeGame<String>.Card
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                let shape = RoundedRectangle(cornerRadius: DrawingConstants.cornerRadius)
                
                if card.isFaceUp {
                    shape.fill(.white)
                    shape.strokeBorder(color, lineWidth: DrawingConstants.lineWidth)
                    Text(card.content)
                        .font(.system(size: min(geometry.size.width, geometry.size.height) * DrawingConstants.fontScale))
                } else if card.isMatched {
                    shape.opacity(0)
                } else {
                    shape.fill(color.gradient)
                }
            }
        }
    }
    
    private struct DrawingConstants {
        static let cornerRadius: CGFloat = 12
        static let lineWidth: CGFloat = 3
        static let fontScale: CGFloat = 0.65
    }
}

// MARK: - AspectVGrid
struct AspectVGrid<Item, ItemView>: View where Item: Identifiable, ItemView: View {
    var items: [Item]
    var aspectRatio: CGFloat
    var content: (Item) -> ItemView
    
    init(items: [Item], aspectRatio: CGFloat, @ViewBuilder content: @escaping (Item) -> ItemView) {
        self.items = items
        self.aspectRatio = aspectRatio
        self.content = content
    }
    
    var body: some View {
        GeometryReader { geometry in
            let width = widthThatFits(itemCount: items.count, in: geometry.size, itemAspectRatio: aspectRatio)
            
            ScrollView {
                LazyVGrid(columns: [adaptiveGridItem(width: width)], spacing: 0) {
                    ForEach(items) { item in
                        content(item)
                            .aspectRatio(aspectRatio, contentMode: .fit)
                    }
                }
            }
        }
    }
    
    private func adaptiveGridItem(width: CGFloat) -> GridItem {
        var gridItem = GridItem(.adaptive(minimum: width))
        gridItem.spacing = 0
        return gridItem
    }
    
    private func widthThatFits(itemCount: Int, in size: CGSize, itemAspectRatio: CGFloat) -> CGFloat {
        var columnCount = 1
        var rowCount = itemCount
        
        repeat {
            let itemWidth = size.width / CGFloat(columnCount)
            let itemHeight = itemWidth / itemAspectRatio
            if CGFloat(rowCount) * itemHeight < size.height {
                break
            }
            columnCount += 1
            rowCount = (itemCount + (columnCount - 1)) / columnCount
        } while columnCount < itemCount
        
        if columnCount > itemCount {
            columnCount = itemCount
        }
        
        return floor(size.width / CGFloat(columnCount))
    }
}

#Preview {
    NavigationStack {
        MemorizeGameView(
            viewModel: MemorizeGameViewModel(
                theme: Theme(
                    name: "Preview",
                    emojis: ["🐶", "🐱", "🐭", "🐹", "🐰", "🦊"],
                    numberOfPairs: 6,
                    color: .orange
                )
            )
        )
    }
}
