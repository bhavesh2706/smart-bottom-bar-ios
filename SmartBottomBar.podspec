Pod::Spec.new do |s|
  s.name             = 'SmartBottomBar'
  s.version          = '1.0.0'
  s.summary          = 'Universal iOS bottom tab bar — nine visual variants, zero dependencies.'
  s.description      = <<-DESC
    Pure native UIKit bottom bar with nine styles (flat, curved, floating, wave,
    liquid glass, notched FAB, material, segmented, sidebar). Swift, SwiftUI, and
    Objective-C friendly. Zero third-party dependencies.
  DESC
  s.homepage         = 'https://github.com/bhavesh2706/smart-bottom-bar-ios'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Bhavesh Barot' => 'bhaveshbarot2706@gmail.com' }
  s.source           = {
    :git => 'https://github.com/bhavesh2706/smart-bottom-bar-ios.git',
    :tag => s.version.to_s
  }
  s.social_media_url = 'https://github.com/bhavesh2706'

  s.ios.deployment_target = '15.0'
  s.swift_versions = ['5.0', '5.5', '5.9']
  s.requires_arc = true

  s.source_files = 'Sources/SmartBottomBar/**/*.{swift,h,m}'
  s.public_header_files = 'Sources/SmartBottomBar/**/*.h'
  s.frameworks = 'UIKit', 'SwiftUI'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'SWIFT_VERSION' => '5.0'
  }
end
