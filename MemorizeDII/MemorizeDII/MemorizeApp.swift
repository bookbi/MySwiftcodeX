//
//  MemorizeApp.swift
//  MemorizeDII
//
//  Created by Yanapat inkham on 15/10/2568 BE.
//

import SwiftUI

@main
struct MemorizeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: EmojiMemoryGame())
        }
    }
}

