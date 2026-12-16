//  MKHapticManagerExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKHapticManager

@main
struct MKHapticManagerExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("MKHapticManager").font(.headline)
            Button("轻触") { MKHapticManager.shared.triggerHaptic(.light) }
            Button("完成") { MKHapticManager.shared.triggerHaptic(.success) }
            Button("自定义") {
                MKHapticManager.shared.triggerHaptic(
                    .custom(duration: 0.25, intensity: 0.6, sharpness: 0.4)
                )
            }
        }
    }
}
