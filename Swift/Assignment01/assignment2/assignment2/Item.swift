//
//  Item.swift
//  assignment2
//
//  Created by Yanapat inkham on 25/10/2568 BE.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
