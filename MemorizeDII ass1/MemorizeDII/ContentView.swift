//
//  ContentView.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 15/10/2568 BE.
//

import SwiftUI

struct ContentView: View {
    // อีโมจิของธีมที่กำลังแสดง (เริ่มว่างจนกว่าจะกดเลือกธีม)
    @State private var currentEmojis: [String] = []
    
    // ฐานข้อมูลอีโมจิรายธีม
    private let plantEmojis   = ["🌲","🌻","🌿","🌵","🌳","🌱","🍀","🌾"]
    private let weatherEmojis = ["☀️","🌤️","🌪️","🌦️","🌧️","⛈️","🌈","🌫️","❄️"]
    private let vehicleEmojis = ["🚗","🚕","🚌","🏎️","🚓","🚑","🛻","🚚","🚜","🚒","🚐"]
    private let sportEmojis   = ["⚽️","🏀","🏈","⚾️","🎾","🏐","🏉","🥎","🏓","🏸","🥊","⛳️"]
    
    // จำนวนการ์ดต่อธีม (ไม่เท่ากัน และ ≥ 4)
    private let plantCount   = 6
    private let weatherCount = 8
    private let vehicleCount = 10
    private let sportCount   = 7   // ใหม่: กีฬา (ให้ไม่เท่ากับธีมอื่น)

    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                // หัวข้อใหญ่
                Text("Memorize!")
                    .font(.largeTitle)
                    .bold()
                
                // กระดานการ์ด
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 65))], spacing: 10) {
                    ForEach(currentEmojis, id: \.self) { emoji in
                        CardView(content: emoji)
                            .aspectRatio(2/3, contentMode: .fit)
                    }
                }
                .padding(.horizontal, 16)
                
                Spacer(minLength: 0)
            }
        }
        // แถบล่างแบบ “Liquid / Pill” รวมปุ่มเป็นก้อนเดียว
        .safeAreaInset(edge: .bottom) {
            ThemeBar {
                // Plants
                ThemeBarItem(symbol: "leaf.fill", title: "Plants") {
                    currentEmojis = Array(plantEmojis.shuffled().prefix(plantCount))
                }
                // Weather
                ThemeBarItem(symbol: "cloud.sun.fill", title: "Weather") {
                    currentEmojis = Array(weatherEmojis.shuffled().prefix(weatherCount))
                }
                // Vehicles
                ThemeBarItem(symbol: "car.fill", title: "Vehicles") {
                    currentEmojis = Array(vehicleEmojis.shuffled().prefix(vehicleCount))
                }
                // Sports (ใหม่)
                ThemeBarItem(symbol: "sportscourt.fill", title: "Sports") {
                    currentEmojis = Array(sportEmojis.shuffled().prefix(sportCount))
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }
}

// MARK: - Liquid Bottom Bar (ก้อนเดียว)
struct ThemeBar<Content: View>: View {
    @ViewBuilder var content: Content
    
    var body: some View {
        HStack(spacing: 0) {
            content
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .overlay(
            Capsule().strokeBorder(.secondary.opacity(0.25), lineWidth: 1)
        )
        .shadow(radius: 6, y: 2) // ให้ลอยนิด ๆ
    }
}

struct ThemeBarItem: View {
    let symbol: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .imageScale(.large)
                    .font(.system(size: 22))  // ไอคอนใหญ่กว่าข้อความ
                Text(title)
                    .font(.caption)           // ให้เล็กกว่า emoji บนการ์ด
            }
            .frame(maxWidth: .infinity)       // กระจายพื้นที่เท่า ๆ กัน
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Card
struct CardView: View {
    @State private var isFaceUp: Bool = false // เริ่มคว่ำหน้า
    let content: String
    
    var body: some View {
        ZStack {
            let shape = RoundedRectangle(cornerRadius: 14)
            if isFaceUp {
                shape.fill(.white)
                shape.strokeBorder(lineWidth: 6)
                Text(content).font(.largeTitle)
            } else {
                shape.fill(.blue)
                shape.strokeBorder(lineWidth: 6)
            }
        }
        .onTapGesture { isFaceUp.toggle() }
        .animation(.default, value: isFaceUp)
    }
}

#Preview {
    ContentView()
}
