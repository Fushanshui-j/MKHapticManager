Pod::Spec.new do |s|
  s.name = 'MKHapticManager'
  s.version = '1.0.0'
  s.summary = '统一调用 Core Haptics 与 UIKit 触觉反馈。'
  s.homepage = 'https://github.com/Fushanshui-j/MKHapticManager'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKHapticManager.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKHapticManager/**/*.swift'
end
