//
//  AspectVGrid.swift
//  assignment4_set
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import SwiftUI

struct AspectVGrid<Item, ItemView>: View where ItemView: View, Item: Identifiable {
    let items: [Item]
    let aspectRatio: CGFloat
    let content: (Item) -> ItemView

    init(_ items: [Item], aspectRatio: CGFloat, @ViewBuilder content: @escaping (Item) -> ItemView) {
        self.items = items
        self.aspectRatio = aspectRatio
        self.content = content
    }

    var body: some View {
        GeometryReader { geo in
            let width = widthThatFits(itemCount: items.count, in: geo.size, itemAspectRatio: aspectRatio)
            LazyVGrid(columns: [adaptiveGridItem(width: width)], spacing: 8) {
                ForEach(items) { item in
                    content(item).aspectRatio(aspectRatio, contentMode: .fit)
                }
            }
            .padding(8)
        }
    }

    private func adaptiveGridItem(width: CGFloat) -> GridItem {
        var gridItem = GridItem(.adaptive(minimum: width), spacing: 8)
        return gridItem
    }

    private func widthThatFits(itemCount: Int, in size: CGSize, itemAspectRatio: CGFloat) -> CGFloat {
        guard itemCount > 0, size.width > 0, size.height > 0, itemAspectRatio > 0 else { return 44 }
        var columnCount = 1
        var rowCount = itemCount
        repeat {
            let itemWidth = max(size.width / CGFloat(columnCount) - 8, 10)
            let itemHeight = itemWidth / itemAspectRatio
            if CGFloat(rowCount) * (itemHeight + 8) < size.height {
                return floor(itemWidth)
            }
            columnCount += 1
            rowCount = (itemCount + (columnCount - 1)) / columnCount
        } while columnCount < itemCount
        let w = size.width / CGFloat(max(columnCount - 1, 1)) - 8
        return floor(max(w, 10))
    }
}
