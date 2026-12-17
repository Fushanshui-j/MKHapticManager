//
//  MKHapticManager.swift
//  MKHapticManager
//
//  Created by Fushanshui on 2025/8/12.
//


import UIKit
import CoreHaptics

/// 触觉反馈管理工具（iOS 16+）
@MainActor public final class MKHapticManager {

    // MARK: - 单例
    public static let shared = MKHapticManager()
    private init() {}

    // MARK: - Core Haptics 相关
    private var hapticEngine: CHHapticEngine?
    private let supportsHaptics: Bool = {
        return CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }()

    // MARK: - 触觉反馈类型
    public enum MKHapticStyle {
        case light      // 轻微震动（类似轻触）
        case medium     // 中等震动（类似按钮点击）
        case heavy      // 强烈震动（类似重要操作）
        case rigid      // 硬脆震动（iOS 13+）
        case soft       // 柔和震动（iOS 13+）
        case success    // 成功通知（带特定震动）
        case warning    // 警告通知
        case error      // 错误通知
        case custom(duration: TimeInterval, intensity: Float, sharpness: Float) // 自定义震动
    }

    // MARK: - 初始化 Core Haptics 引擎
    // 仅在需要播放时启动，避免应用进入后台后在 stoppedHandler 里立即重启。
    private func activeEngine() throws -> CHHapticEngine {
        if let hapticEngine {
            try hapticEngine.start()
            return hapticEngine
        }
        let engine = try CHHapticEngine()
        engine.isAutoShutdownEnabled = true
        try engine.start()
        hapticEngine = engine
        return engine
    }

    public func triggerHaptic(_ style: MKHapticStyle) {
        if case let .custom(duration, intensity, sharpness) = style {
            guard duration.isFinite, duration > 0, intensity.isFinite, sharpness.isFinite else { return }
        }
        DispatchQueue.main.async {
            if self.supportsHaptics {
                self.playCoreHaptic(style) // 优先使用 Core Haptics
            } else {
                self.playLegacyHaptic(style) // 降级到 UIImpactFeedbackGenerator
            }
        }
    }

    // MARK: - Core Haptics 实现（iOS 13+）
    @available(iOS 13.0, *)
    private func playCoreHaptic(_ style: MKHapticStyle) {
        do {
            let events: [CHHapticEvent]

            switch style {
            case .light, .medium, .heavy, .rigid, .soft:
                let intensity: Float
                let sharpness: Float

                switch style {
                case .light:  (intensity, sharpness) = (0.5, 0.3)
                case .medium: (intensity, sharpness) = (0.8, 0.5)
                case .heavy:  (intensity, sharpness) = (1.0, 0.7)
                case .rigid:  (intensity, sharpness) = (0.9, 0.9)
                case .soft:   (intensity, sharpness) = (0.4, 0.1)
                default:      (intensity, sharpness) = (0.8, 0.5)
                }

                events = [
                    CHHapticEvent(
                        eventType: .hapticTransient,
                        parameters: [
                            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                        ],
                        relativeTime: 0
                    )
                ]

            case .success, .warning, .error:
                let feedbackType: UINotificationFeedbackGenerator.FeedbackType
                switch style {
                case .success: feedbackType = .success
                case .warning: feedbackType = .warning
                case .error:   feedbackType = .error
                default:      feedbackType = .success
                }

                // 降级到 UINotificationFeedbackGenerator（Core Haptics 无直接等效 API）
                UINotificationFeedbackGenerator().notificationOccurred(feedbackType)
                return

            case .custom(let duration, let intensity, let sharpness):
                let intensity = min(1, max(0, intensity))
                let sharpness = min(1, max(0, sharpness))
                events = [
                    CHHapticEvent(
                        eventType: .hapticContinuous,
                        parameters: [
                            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                        ],
                        relativeTime: 0,
                        duration: duration
                    )
                ]
            }

            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try activeEngine().makePlayer(with: pattern)
            try player.start(atTime: 0)

        } catch {
            hapticEngine = nil
            debugPrint("Core Haptics 播放失败: \(error)")
            playLegacyHaptic(style) // 失败时降级
        }
    }

    // MARK: - 降级方案（iOS 10+）
    private func playLegacyHaptic(_ style: MKHapticStyle) {
        switch style {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .rigid:
            if #available(iOS 13.0, *) {
                UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            } else {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            }
        case .soft:
            if #available(iOS 13.0, *) {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            } else {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .custom:
            // 自定义震动在旧系统上降级为中等强度
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }
}
