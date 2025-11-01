
//
//  ContentView.swift
//  
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//
import SwiftUI

struct ContentView: View {
    // เก็บอีโมจิของธีมที่กำลังแสดง (เริ่มต้นว่างจนกว่าจะกดเลือกธีม)
    @State private var currentEmojis: [String] = []
    
    // ธีมต่างๆ (ฐานข้อมูลอีโมจิแบบง่าย)
    private let plantEmojis  = ["🌲","🌻","🌿","🌵","🌳","🌱","🍀","🌾"]
    private let weatherEmojis = ["☀️","🌤️","🌪️","🌦️","🌧️","⛈️","🌈","🌫️","❄️"]
    private let vehicleEmojis = ["🚗","🚕","🚌","🏎️","🚓","🚑","🛻","🚚","🚜","🚒","🚐"]
    
    // จำนวนการ์ดต่อธีม (ต้องไม่เท่ากัน และไม่ต่ำกว่า 4)
    private let plantCount   = 6
    private let weatherCount = 8
    private let vehicleCount = 10
    
    var body: some View {
        VStack(spacing: 16) {
            // 1) หัวข้อใหญ่ Memorize!
            Text("Memorize!")
                .font(.largeTitle)
                .bold()
            
            // 2) กระดานการ์ด (เริ่มคว่ำหน้า)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 65))], spacing: 10) {
                ForEach(currentEmojis, id: \.self) { emoji in
                    CardView(content: emoji) // การ์ดเริ่ม "คว่ำหน้า"
                        .aspectRatio(2/3, contentMode: .fit)
                }
            }
            .padding(.horizontal, 16)
            
            Spacer(minLength: 8)
            
            // 3) ปุ่มเลือกธีม (ไอคอน + ข้อความ แนวตั้ง)
            HStack {
                themeButton(
                    symbol: "leaf.fill",
                    title: "Plants"
                ) {
                    // เลือกธีมพืช -> สุ่มลำดับ + ตัดให้ได้ 6 ใบ
                    currentEmojis = Array(plantEmojis.shuffled().prefix(plantCount))
                }
                
                Spacer()
                
                themeButton(
                    symbol: "cloud.sun.fill",
                    title: "Weather"
                ) {
                    // เลือกธีมอากาศ -> สุ่มลำดับ + ตัดให้ได้ 8 ใบ
                    currentEmojis = Array(weatherEmojis.shuffled().prefix(weatherCount))
                }
                
                Spacer()
                
                themeButton(
                    symbol: "car.fill",
                    title: "Vehicles"
                ) {
                    // เลือกธีมยานพาหนะ -> สุ่มลำดับ + ตัดให้ได้ 10 ใบ
                    currentEmojis = Array(vehicleEmojis.shuffled().prefix(vehicleCount))
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 12)
        }
    }
    
    // ปุ่มธีม (มีรูป + ข้อความแนวตั้ง และกดแล้วสับไพ่ใหม่เสมอ)
    private func themeButton(symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button {
            action() // แต่ละธีมจะสับไพ่ใหม่ทุกครั้ง
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .imageScale(.large)
                    .font(.system(size: 34)) // รูปใหญ่กว่าข้อความ
                Text(title)
                    .font(.caption)          // ข้อความเล็กกว่า emoji บนการ์ดอย่างชัดเจน
            }
        }
        .buttonStyle(.plain)
    }
}

// การ์ด: เริ่ม "คว่ำหน้า" ตามข้อกำหนด
struct CardView: View {
    @State private var isFaceUp: Bool = false // false = คว่ำหน้า
    let content: String
    
    var body: some View {
        ZStack {
            let shape = RoundedRectangle(cornerRadius: 14)
            if isFaceUp {
                // หงายหน้า
                shape
                    .fill(.white)
                shape
                    .strokeBorder(lineWidth: 6)
                Text(content)
                    .font(.largeTitle) // ใหญ่กว่าข้อความบนปุ่มธีม
            } else {
                // คว่ำหน้า
                shape
                    .fill(.blue)
                shape
                    .strokeBorder(lineWidth: 6)
            }
        }
        .onTapGesture {
            // แตะเพื่อพลิกหน้า/หลัง (UI prototype)
            isFaceUp.toggle()
        }
        .animation(.default, value: isFaceUp)
    }
}

// Preview แบบเดิม เพื่อรองรับ iOS ต่ำกว่า 17 และ Xcode เวอร์ชันก่อนหน้า
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewLayout(.sizeThatFits)
            .padding()
    }
}

