//  Created by Fushanshui

import UIKit
import MKHapticManager

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: MKDemoController())
        navigation.view.tintColor = .systemIndigo
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}


/// 垂直排列演示内容，窄屏和横屏下可滚动。
@MainActor
class MKGallery: UIViewController {
    let stack = UIStackView()
    let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        status.textColor = .secondaryLabel
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.numberOfLines = 0
    }

    func section(_ text: String) {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        stack.addArrangedSubview(label)
    }

    func row(_ views: [UIView], equal: Bool = true) {
        let line = UIStackView(arrangedSubviews: views)
        line.spacing = 12
        line.alignment = .center
        line.distribution = equal ? .fillEqually : .fill
        stack.addArrangedSubview(line)
    }

    func action(_ title: String, _ block: @escaping () -> Void) -> UIButton {
        var config = UIButton.Configuration.tinted()
        config.title = title
        config.cornerStyle = .medium
        config.buttonSize = .large
        return UIButton(configuration: config, primaryAction: UIAction { _ in block() })
    }
}

import CoreHaptics

final class MKDemoController: MKGallery {
    private let duration = UISlider()
    private let intensity = UISlider()
    private let sharpness = UISlider()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MKHapticManager"
        section("碰撞反馈")
        row([trigger("轻", .light), trigger("中", .medium), trigger("重", .heavy)])
        row([trigger("硬朗", .rigid), trigger("柔和", .soft)])
        section("通知反馈")
        row([trigger("成功", .success), trigger("警告", .warning), trigger("错误", .error)])
        section("连续触觉")
        slider(duration, "时长（秒）", 0.35, 0.05, 1.5)
        slider(intensity, "强度", 0.7)
        slider(sharpness, "锐度", 0.4)
        row([action("播放自定义触觉") { [weak self] in
            guard let self else { return }
            play(.custom(duration: TimeInterval(duration.value),
                         intensity: intensity.value, sharpness: sharpness.value), "自定义")
        }])
        status.text = capability
        stack.addArrangedSubview(status)
    }

    private var capability: String {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
            ? "设备支持 Core Haptics" : "当前设备不支持 Core Haptics。请在支持触觉的 iPhone 上体验。"
    }

    private func slider(_ control: UISlider, _ text: String, _ value: Float,
                        _ lower: Float = 0, _ upper: Float = 1) {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 14, weight: .medium)
        label.widthAnchor.constraint(equalToConstant: 128).isActive = true
        control.minimumValue = lower
        control.maximumValue = upper
        control.value = value
        control.accessibilityLabel = text
        control.addAction(UIAction { [weak label, weak control] _ in
            label?.text = text + String(format: "  %.2f", control?.value ?? 0)
        }, for: .valueChanged)
        control.sendActions(for: .valueChanged)
        row([label, control], equal: false)
    }

    private func trigger(_ text: String, _ style: MKHapticManager.MKHapticStyle) -> UIButton {
        action(text) { [weak self] in self?.play(style, text) }
    }

    private func play(_ style: MKHapticManager.MKHapticStyle, _ name: String) {
        MKHapticManager.shared.triggerHaptic(style)
        status.text = "已请求「\(name)」反馈。\(capability)"
    }
}
