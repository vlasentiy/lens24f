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
  s.source_files = 'lens24f/Sources/lens24f/**/*.swift'
  s.resource_bundles = {'lens24f_privacy' => ['lens24f/Sources/lens24f/PrivacyInfo.xcprivacy']}
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'

  # Lens24: rebuild from local ios/lens24 when available (includes WOUtils fixes), else GitHub 0.0.1.
  s.prepare_command = <<-CMD
    set -euo pipefail
    DEST="Frameworks/Lens24.xcframework"
    LOCAL="../../../ios/lens24"
    if [ -d "$LOCAL/Lens24.xcodeproj" ]; then
      echo "Building Lens24.xcframework from local source at $LOCAL"
      (cd "$LOCAL" && ./scripts/build_xcframework.sh --rebuild)
      mkdir -p Frameworks
      rm -rf "$DEST"
      cp -R "$LOCAL/Lens24.xcframework" "$DEST"
    elif [ ! -d "$DEST" ]; then
      TMP="$(mktemp -d)"
      git clone --depth 1 --branch 0.0.1 https://github.com/vlasentiy/Lens24_iOS.git "$TMP/Lens24_iOS"
      mkdir -p Frameworks
      cp -R "$TMP/Lens24_iOS/Lens24.xcframework" "$DEST"
      rm -rf "$TMP"
    fi
  CMD
  s.vendored_frameworks = 'Frameworks/Lens24.xcframework'
  s.preserve_paths = 'Frameworks/**/*', 'lens24f/**/*'

  # Device-only XCFramework (ios-arm64). Simulator is not supported by Lens24 0.0.1.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
