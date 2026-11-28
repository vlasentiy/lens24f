#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint lens24f.podspec` to validate before publishing.
#
# iOS binaries: https://github.com/vlasentiy/lens24f-ios (tag v<version>)
# Maintainer Swift dev: LENS24F_IOS_SOURCE=1 pod install
#
Pod::Spec.new do |s|
  s.name             = 'lens24f'
  s.version          = '0.0.1'
  s.summary          = 'Flutter plugin for Lens24 card scanning.'
  s.description      = <<-DESC
Flutter plugin bridging the Lens24 iOS/Android card recognizer SDKs.
                       DESC
  s.homepage         = 'https://github.com/vlasentiy/lens24f'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Vlas Artanov' => 'vlas.artanov@gmail.com' }
  s.source           = { :path => '.' }
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'

  binaries_repo = 'https://github.com/vlasentiy/lens24f-ios.git'
  binaries_tag = "v#{s.version}"
  ios_source_mode = ENV['LENS24F_IOS_SOURCE'] == '1'

  s.resource_bundles = {
    'lens24f_privacy' => ['lens24f/Sources/lens24f/PrivacyInfo.xcprivacy']
  }

  if ios_source_mode
    s.source_files = 'lens24f/Sources/lens24f/**/*.swift'
    s.prepare_command = <<-CMD
      set -euo pipefail
      if [ "${LENS24_MAINTAINER:-}" != "1" ]; then
        echo "error: LENS24F_IOS_SOURCE=1 is maintainer-only. Set LENS24_MAINTAINER=1 with sibling lens24i." >&2
        exit 1
      fi
      DEST="Frameworks/Lens24.xcframework"
      if [ -d "$DEST" ] && [ "${LENS24F_FORCE_FRAMEWORK_REBUILD:-}" != "1" ]; then
        exit 0
      fi
      LOCAL="../../../ios/lens24i"
      if [ -d "$LOCAL/Lens24.xcodeproj" ]; then
        echo "Building Lens24.xcframework from local source at $LOCAL"
        (cd "$LOCAL" && ./scripts/build_xcframework.sh --rebuild)
        mkdir -p Frameworks
        cp -R "$LOCAL/Lens24.xcframework" "$DEST"
      else
        echo "error: Lens24.xcframework missing. Set up lens24i at $LOCAL or place Frameworks/Lens24.xcframework" >&2
        exit 1
      fi
    CMD
    s.vendored_frameworks = 'Frameworks/Lens24.xcframework'
    s.preserve_paths = 'Frameworks/**/*', 'lens24f/**/*'
  else
    s.vendored_frameworks = 'Frameworks/Lens24.xcframework', 'Frameworks/lens24f.xcframework'
    s.prepare_command = <<-CMD
      set -euo pipefail
      LENS24="Frameworks/Lens24.xcframework"
      PLUGIN="Frameworks/lens24f.xcframework"
      STAMP="Frameworks/.lens24f-ios-tag"
      if [ -d "$LENS24" ] && [ -d "$PLUGIN" ] && [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "#{binaries_tag}" ]; then
        exit 0
      fi
      echo "Fetching iOS frameworks from #{binaries_repo} (#{binaries_tag})"
      TMP="$(mktemp -d)"
      trap 'rm -rf "$TMP"' EXIT
      git clone --depth 1 --branch "#{binaries_tag}" "#{binaries_repo}" "$TMP/lens24f-ios"
      mkdir -p Frameworks
      rm -rf "$LENS24" "$PLUGIN"
      cp -R "$TMP/lens24f-ios/Frameworks/Lens24.xcframework" "$TMP/lens24f-ios/Frameworks/lens24f.xcframework" Frameworks/
      echo "#{binaries_tag}" > "$STAMP"
    CMD
    s.preserve_paths = 'Frameworks/**/*', 'lens24f/Sources/lens24f/PrivacyInfo.xcprivacy'
  end

  # Device-only XCFramework (ios-arm64). Simulator is not supported by Lens24 0.0.1.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
