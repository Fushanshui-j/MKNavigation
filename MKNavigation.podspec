Pod::Spec.new do |s|
  s.name = 'MKNavigation'
  s.version = '1.0.0'
  s.summary = 'UIKit 导航栏显示、返回按钮和交互式返回手势管理。'
  s.homepage = 'https://github.com/Fushanshui-j/MKNavigation'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKNavigation.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKNavigation/**/*.swift'
end
