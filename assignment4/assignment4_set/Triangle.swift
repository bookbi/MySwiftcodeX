//
//  Triangle.swift
//  assignment4_set
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))      // จุดบนสุด
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))   // ล่างขวา
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))   // ล่างซ้าย
        path.closeSubpath()
        return path
    }
}
