#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint lens24f.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'lens24f'
  s.version          = '0.0.1'
  s.summary          = 'Flutter plugin for Lens24 card scanning.'
  s.description      = <<-DESC
Flutter plugin bridging the Lens24 iOS/Android card recognizer SDKs.
                       DESC
  s.homepage         = 'https://github.com/vlasentiy/Lens24_iOS'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Vlasentiy' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'

  ios_dir = File.dirname(__FILE__)
  lens24_xcframework = File.join(ios_dir, 'Frameworks/Lens24.xcframework')
  plugin_xcframework = File.join(ios_dir, 'Frameworks/lens24f.xcframework')
  prebuilt_plugin = File.directory?(plugin_xcframework)

  # Privacy manifest stays in-repo (not secret); Swift sources are omitted when the bridge is prebuilt.
  s.resource_bundles = {
    'lens24f_privacy' => ['lens24f/Sources/lens24f/PrivacyInfo.xcprivacy']
  }

  if prebuilt_plugin
    s.vendored_frameworks = 'Frameworks/Lens24.xcframework', 'Frameworks/lens24f.xcframework'
    s.prepare_command = <<-CMD
      set -euo pipefail
      if [ ! -d "Frameworks/Lens24.xcframework" ]; then
        echo "error: Frameworks/Lens24.xcframework is required for the prebuilt lens24f plugin" >&2
        exit 1
      fi
      if [ ! -d "Frameworks/lens24f.xcframework" ]; then
        echo "error: Frameworks/lens24f.xcframework is required" >&2
        exit 1
      fi
    CMD
    s.preserve_paths = 'Frameworks/**/*', 'lens24f/Sources/lens24f/PrivacyInfo.xcprivacy'
  else
    s.source_files = 'lens24f/Sources/lens24f/**/*.swift'
    s.prepare_command = <<-CMD
      set -euo pipefail
      DEST="Frameworks/Lens24.xcframework"
      if [ -d "$DEST" ]; then
        exit 0
      fi
      LOCAL="../../../ios/lens24i"
      if [ -d "$LOCAL/Lens24.xcodeproj" ]; then
        echo "Building Lens24.xcframework from local source at $LOCAL"
        (cd "$LOCAL" && ./scripts/build_xcframework.sh --rebuild)
        mkdir -p Frameworks
        cp -R "$LOCAL/Lens24.xcframework" "$DEST"
      else
        echo "error: Lens24.xcframework missing. Clone lens24i locally or run ios/scripts/build_lens24f_xcframework.sh" >&2
        exit 1
      fi
    CMD
    s.vendored_frameworks = 'Frameworks/Lens24.xcframework'
    s.preserve_paths = 'Frameworks/**/*', 'lens24f/**/*'
  end

  # Device-only XCFramework (ios-arm64). Simulator is not supported by Lens24 0.0.1.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
