//
//  Theme.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

// MARK: - RGBAColor (Codable Color wrapper)
struct RGBAColor: Codable, Hashable {
    var r: Double
    var g: Double
    var b: Double
    var a: Double = 1
    
    init(_ color: Color) {
        let ui = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.r = Double(r)
        self.g = Double(g)
        self.b = Double(b)
        self.a = Double(a)
    }
    
    var color: Color {
        Color(red: r, green: g, blue: b).opacity(a)
    }
    
    // Predefined colors
    static let blue = RGBAColor(.blue)
    static let red = RGBAColor(.red)
    static let green = RGBAColor(.green)
    static let orange = RGBAColor(.orange)
    static let pink = RGBAColor(.pink)
    static let purple = RGBAColor(.purple)
}

// MARK: - Theme (Model)
struct Theme: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var emojis: [String]
    var numberOfPairs: Int
    var color: RGBAColor
    
    var sample: String {
        emojis.prefix(6).joined(separator: " ")
    }
}
