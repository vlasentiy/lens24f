# frozen_string_literal: true

# Maintainer-only: read ios/lens24.properties (gitignored) for local lens24i development.
# Also used from lens24f.podspec; example/ios/Podfile may call apply_env! for XCTest / tooling.

module Lens24Properties
  DEFAULT_LENS24I_REL = "../../../ios/lens24i"

  module_function

  # Flutter CocoaPods loads the podspec via .symlinks/plugins/lens24f/ios; resolve to the real plugin tree.
  def resolve_plugin_ios_dir(dir)
    File.realpath(dir)
  rescue SystemCallError
    File.expand_path(dir)
  end

  def load(base_dir)
    props = {}
    path = File.join(resolve_plugin_ios_dir(base_dir), "lens24.properties")
    return props unless File.file?(path)

    File.foreach(path) do |line|
      line = line.strip
      next if line.empty? || line.start_with?("#")

      key, val = line.split("=", 2)
      next unless key && val

      props[key.strip] = val.strip
    end
    props
  end

  def lens24i_dir(props, base_dir)
    if props["dir"] && !props["dir"].empty?
      File.expand_path(props["dir"])
    else
      File.expand_path(DEFAULT_LENS24I_REL, resolve_plugin_ios_dir(base_dir))
    end
  end

  def lens24i_present?(props, base_dir)
    File.directory?(File.join(lens24i_dir(props, base_dir), "Lens24.xcodeproj"))
  end

  # Mirrors android/lens24_include.gradle: default local when lens24i checkout exists.
  def use_local?(props, base_dir)
    present = lens24i_present?(props, base_dir)
    if props.key?("useLocal")
      return props["useLocal"] == "true" && present
    end
    present
  end

  def rebuild_native?(props)
    return true if ENV["LENS24F_FORCE_FRAMEWORK_REBUILD"] == "1"

    props["rebuildNative"] == "true"
  end

  def ios_source_mode?(props, base_dir)
    return true if ENV["LENS24F_IOS_SOURCE"] == "1"

    use_local?(props, base_dir)
  end

  def apply_env!(base_dir)
    props = load(base_dir)
    if use_local?(props, base_dir)
      ENV["LENS24F_IOS_SOURCE"] = "1"
      ENV["LENS24_MAINTAINER"] = "1"
      ENV["LENS24_IOS_DIR"] = lens24i_dir(props, base_dir)
    elsif props["useLocal"] == "false"
      ENV.delete("LENS24F_IOS_SOURCE")
      ENV.delete("LENS24_MAINTAINER")
      ENV.delete("LENS24_IOS_DIR")
    end

    if rebuild_native?(props)
      ENV["LENS24F_FORCE_FRAMEWORK_REBUILD"] = "1"
    else
      ENV.delete("LENS24F_FORCE_FRAMEWORK_REBUILD") unless ENV["LENS24F_FORCE_FRAMEWORK_REBUILD"] == "1"
    end
  end
end
