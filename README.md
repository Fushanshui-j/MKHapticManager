# MKHapticManager

统一调用 Core Haptics 与 UIKit 触觉反馈。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKHapticManagerExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKHapticManagerExample.swift)。

在支持触觉的 iPhone 真机上点击三个按钮比较效果。模拟器无法验证震动。主线程调用，持续时间以秒为单位，强度与锐度使用 0 到 1 之间的数值。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKHapticManager`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKHapticManager", package: "MKHapticManager")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKHapticManager.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKHapticManager', :path => '../MKHapticManager'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKHapticManager', :git => 'https://github.com/Fushanshui-j/MKHapticManager.git', :tag => '1.0.0'
```

依赖情况：仅使用系统框架。

## 使用片段

```swift
import MKHapticManager

Button("轻触") { MKHapticManager.shared.triggerHaptic(.light) }
Button("完成") { MKHapticManager.shared.triggerHaptic(.success) }
Button("自定义") {
    MKHapticManager.shared.triggerHaptic(
        .custom(duration: 0.25, intensity: 0.6, sharpness: 0.4)
    )
}
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。
