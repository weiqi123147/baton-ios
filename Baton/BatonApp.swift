// 应援棒 App 入口：纯 SwiftUI + CoreBluetooth，界面照搬网页控制台
import SwiftUI

@main
struct BatonApp: App {
    var body: some Scene {
        WindowGroup {
            ControlView()
                .preferredColorScheme(.dark)
        }
    }
}
