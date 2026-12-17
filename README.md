# MKHapticManager

统一调用 Core Haptics 与 UIKit 触觉反馈。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKHapticManagerExample.xcodeproj](Example/MKHapticManagerExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例直接引用本地 Package，可在 [示例源码](Example/MKHapticManagerExample.swift) 中查看完整实现。

UIKit 演示系统反馈和自定义振动。模拟器可检查按钮和提示，实际触感需要使用支持触觉反馈的 iPhone。

<img src="Docs/MKHapticManager1.jpg" width="275" alt="MKHapticManager 示例">

## 案例演练 · 用真机比较三类触感

1. 在支持触觉的 iPhone 上依次点「轻」「中」「重」，保持相同握持方式，对比碰撞强度。再对比「硬朗」与「柔和」。
2. 依次点「成功」「警告」「错误」，对比反馈节奏。提交表单时可在收到结果后选择相应反馈，避免用户刚点击就收到成功提示。
3. 在「连续触觉」中先使用默认值播放，再单独改变下表中的一项，每次点「播放自定义触觉」。

| 参数 | 示例初值 | 建议试验 |
| --- | --- | --- |
| duration | 0.35 秒 | 调到 1 秒，比较持续时间 |
| intensity | 0.7 | 降到 0.2，比较强弱 |
| sharpness | 0.4 | 分别设为 0 和 1，比较柔和与清脆的差异 |

底部的「已请求」表示按钮事件已执行。若设备不支持 Core Haptics，可从能力提示判断为什么自定义参数没有预期差异。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKHapticManager.git`，选择分支 `master`，将 `MKHapticManager` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKHapticManager.git", branch: "master")

// target.dependencies
.product(name: "MKHapticManager", package: "MKHapticManager")
```

### CocoaPods

```ruby
pod 'MKHapticManager', :git => 'https://github.com/Fushanshui-j/MKHapticManager.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## UIKit 用法

在主线程的按钮事件中调用。

```swift
import UIKit
import MKHapticManager

MKHapticManager.shared.triggerHaptic(.light)
MKHapticManager.shared.triggerHaptic(.success)
MKHapticManager.shared.triggerHaptic(
    .custom(duration: 0.35, intensity: 0.7, sharpness: 0.4)
)
```

| 类型 | 可选值 |
|---|---|
| 碰撞 | `.light`、`.medium`、`.heavy`、`.rigid`、`.soft` |
| 通知 | `.success`、`.warning`、`.error` |
| 连续触觉 | `.custom(duration:intensity:sharpness:)`，时长用秒，强度与锐度范围为 0 到 1 |

不支持 Core Haptics 的设备走 UIKit 反馈路径，自定义触觉降级为中等碰撞。模拟器可验证事件和提示，真实触感请用支持触觉的 iPhone 验证。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
