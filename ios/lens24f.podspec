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
  s.version          = '1.0.1'
  s.summary          = 'Flutter plugin for Lens24 card scanning.'
  s.description      = <<-DESC
Flutter plugin bridging the Lens24 iOS/Android card recognizer SDKs.
                       DESC
  s.homepage         = 'https://github.com/vlasentiy/lens24f'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Vlas Artanov' => 'vlas.artanov@gmail.com' }
  s.source           = { :path => '.' }
  s.dependency 'Flutter'
  s.platform = :ios, '15.6'
  s.swift_version = '5.0'

  # Native iOS zip tag (lens24f-ios); may stay on v1.0.0 for Dart-only patch releases.
  ios_binaries_version = '1.0.0'
  binaries_tag = "v#{ios_binaries_version}"
  release_base = "https://github.com/vlasentiy/lens24f-ios/releases/download/#{binaries_tag}"
  lens24_zip_url = "#{release_base}/Lens24.xcframework.zip"
  lens24f_zip_url = "#{release_base}/lens24f.xcframework.zip"
  # Updated by ios/scripts/publish_lens24f_ios.sh --release-assets after zips are built.
  lens24_zip_sha256 = '4b50cc56aa568dcce9675600e056aa0dc97856e182eb986f967dd43ce3d8d885'
  lens24f_zip_sha256 = '82ef44c519896f0750b671afdecfbe204202f7dcfd0de0d81067bbecdbd30b28'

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
      framework_ok() {
        [ -f "$LENS24/Info.plist" ] && [ -f "$PLUGIN/Info.plist" ]
      }
      if framework_ok && [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "#{binaries_tag}" ] && [ "#{force_framework_rebuild ? '1' : '0'}" != "1" ] && [ "${LENS24F_FORCE_FRAMEWORK_REBUILD:-}" != "1" ]; then
        exit 0
      fi
      fetch_and_unpack() {
        local url="$1"
        local expected="$2"
        local dest_name="$3"
        local zip="${TMP}/${dest_name}.zip"
        echo "Downloading ${url}"
        curl -fL --retry 3 -o "$zip" "$url"
        echo "${expected}  ${zip}" | shasum -a 256 -c -
        rm -rf "${TMP}/${dest_name}"
        # Release zips are built with `ditto -c -k --keepParent`; extract to TMP root.
        ditto -x -k "$zip" "$TMP"
        [ -d "${TMP}/${dest_name}" ] || { echo "error: ${dest_name} missing after unpack" >&2; exit 1; }
      }
      echo "Fetching iOS XCFrameworks from GitHub Release #{binaries_tag}"
      TMP="$(mktemp -d)"
      trap 'rm -rf "$TMP"' EXIT
      mkdir -p Frameworks
      rm -rf "$LENS24" "$PLUGIN"
      fetch_and_unpack "#{lens24_zip_url}" "#{lens24_zip_sha256}" "Lens24.xcframework"
      fetch_and_unpack "#{lens24f_zip_url}" "#{lens24f_zip_sha256}" "lens24f.xcframework"
      cp -R "${TMP}/Lens24.xcframework" "${TMP}/lens24f.xcframework" Frameworks/
      echo "#{binaries_tag}" > "$STAMP"
    CMD
    s.preserve_paths = 'Frameworks/**/*', 'lens24f/Sources/lens24f/PrivacyInfo.xcprivacy'
  end

  # Lens24 ships device + simulator stub slices; real scanning needs a physical iPhone.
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
