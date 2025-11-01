import SwiftUI

@main
struct MyApp: App {
    @AppStorage("accentName") private var accentName: String = "blue"

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color.accentUL(from: accentName)) // ใช้ helper ที่ไม่ชนชื่อเดิม
        }
    }
}

// Helper: แปลงชื่อธีม -> สี (ตั้งชื่อ accentUL กันชนกับของเดิม)
extension Color {
    static func accentUL(from name: String) -> Color {
        switch name {
        case "pink": return .pink
        case "green": return .green
        case "orange": return .orange
        default: return .blue
        }
    }
}
