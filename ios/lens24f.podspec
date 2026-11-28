#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint lens24f.podspec` to validate before publishing.
#
# iOS binaries: https://github.com/vlasentiy/lens24f-ios (tag v<version>)
# Maintainer Swift dev: ios/lens24.properties (useLocal=true) or LENS24F_IOS_SOURCE=1
#
require_relative 'lens24_properties'

plugin_ios_dir = Lens24Properties.resolve_plugin_ios_dir(File.dirname(__FILE__))
lens24_props = Lens24Properties.load(plugin_ios_dir)
lens24_local_dir = Lens24Properties.lens24i_dir(lens24_props, plugin_ios_dir)
ios_source_mode = Lens24Properties.ios_source_mode?(lens24_props, plugin_ios_dir)
force_framework_rebuild = Lens24Properties.rebuild_native?(lens24_props)

if ios_source_mode
  ENV["LENS24_MAINTAINER"] = "1"
  ENV["LENS24F_IOS_SOURCE"] = "1"
  ENV["LENS24_IOS_DIR"] = lens24_local_dir
end
ENV["LENS24F_FORCE_FRAMEWORK_REBUILD"] = "1" if force_framework_rebuild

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

  s.resource_bundles = {
    'lens24f_privacy' => ['lens24f/Sources/lens24f/PrivacyInfo.xcprivacy']
  }

  if ios_source_mode
    # Link vendored Lens24 into the pod; dynamic lens24f.framework cannot re-export hidden Lens24 symbols.
    s.static_framework = true
    s.source_files = 'lens24f/Sources/lens24f/**/*.swift'
    s.prepare_command = <<-CMD
      set -euo pipefail
      if [ "${LENS24_MAINTAINER:-}" != "1" ] && [ "${LENS24F_IOS_SOURCE:-}" != "1" ]; then
        echo "error: local lens24i mode is maintainer-only. Set useLocal=true in ios/lens24.properties or LENS24_MAINTAINER=1." >&2
        exit 1
      fi
      DEST="Frameworks/Lens24.xcframework"
      lens24_header="${DEST}/ios-arm64/Lens24.framework/Headers/Lens24.h"
      lens24_framework_ok() {
        [ -f "$lens24_header" ] && grep -q 'setLicenseKey' "$lens24_header"
      }
      force_rebuild="#{force_framework_rebuild ? '1' : '0'}"
      if [ "${LENS24F_FORCE_FRAMEWORK_REBUILD:-}" = "1" ]; then
        force_rebuild=1
      fi
      if ! lens24_framework_ok; then
        force_rebuild=1
      fi
      if [ -d "$DEST" ] && [ "$force_rebuild" != "1" ]; then
        exit 0
      fi
      LOCAL="#{lens24_local_dir}"
      if [ -d "$LOCAL/Lens24.xcodeproj" ]; then
        echo "Building Lens24.xcframework from local source at $LOCAL"
        (cd "$LOCAL" && ./scripts/build_xcframework.sh --rebuild)
        mkdir -p Frameworks
        rm -rf "$DEST"
        cp -R "$LOCAL/Lens24.xcframework" "$DEST"
        if ! lens24_framework_ok; then
          echo "error: ${lens24_header} missing Lens24 license APIs (setLicenseKey). Rebuild lens24i and retry." >&2
          exit 1
        fi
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
      if [ -d "$LENS24" ] && [ -d "$PLUGIN" ] && [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "#{binaries_tag}" ] && [ "#{force_framework_rebuild ? '1' : '0'}" != "1" ] && [ "${LENS24F_FORCE_FRAMEWORK_REBUILD:-}" != "1" ]; then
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
  lens24_pod_slice = '"${PODS_TARGET_SRCROOT}/Frameworks/Lens24.xcframework/ios-arm64"'
  # PODS_TARGET_SRCROOT is empty on the host app; use the Flutter plugin symlink path.
  lens24_app_slice = '"${PODS_ROOT}/../.symlinks/plugins/lens24f/ios/Frameworks/Lens24.xcframework/ios-arm64"'
  pod_xcconfig = {
    "DEFINES_MODULE" => "YES",
    "EXCLUDED_ARCHS[sdk=iphonesimulator*]" => "i386",
  }
  if ios_source_mode
    # Swift bridge compiles against vendored Lens24; prebuilt lens24f.xcframework already links it.
    pod_xcconfig["OTHER_LDFLAGS"] = "$(inherited) -framework Lens24"
    pod_xcconfig["FRAMEWORK_SEARCH_PATHS"] = "$(inherited) #{lens24_pod_slice}"
    s.user_target_xcconfig = {
      "FRAMEWORK_SEARCH_PATHS" => "$(inherited) #{lens24_app_slice}",
      "OTHER_LDFLAGS" => "$(inherited) -framework Lens24",
    }
  end
  s.pod_target_xcconfig = pod_xcconfig
end
