//
//  Assignment_6App.swift
//  Assignment_6
//
//  Created by Yanapat inkham on 30/10/2568 BE.
//

import SwiftUI

@main
struct Assignment6App: App {
    @StateObject private var themeStore = ThemeStore()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ThemeChooserView()
            }
            .environmentObject(themeStore)
        }
    }
}
