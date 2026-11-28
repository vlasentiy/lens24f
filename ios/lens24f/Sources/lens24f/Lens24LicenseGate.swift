import Foundation
import Security

enum Lens24ScanAccess {
  case licensed
  case trial
  case denied(message: String)
}

final class Lens24LicenseGate {
  private static let trialDurationMs: Int64 = 30 * 24 * 60 * 60 * 1000

  func validateInitLicense(_ license: String, bundleIdentifier: String) -> String? {
    switch Lens24LicenseVerifier.verify(token: license, bundleIdentifier: bundleIdentifier) {
    case .valid:
      return nil
    case .expired:
      return "License has expired."
    case .appIdMismatch:
      return "License is not valid for bundle id \(bundleIdentifier)."
    case .wrongPlatform:
      return "License is not issued for this iOS bundle identifier."
    case .badSignature:
      return "License signature is invalid."
    case .malformed:
      return "License string is malformed."
    }
  }

  func resolveScanAccess(
    storedLicense: String?,
    bundleIdentifier: String,
    nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
  ) -> Lens24ScanAccess {
    let effectiveNowMs = recordAndClampClock(nowMs: nowMs)

    if let storedLicense {
      switch Lens24LicenseVerifier.verify(
        token: storedLicense,
        bundleIdentifier: bundleIdentifier,
        nowSeconds: effectiveNowMs / 1000
      ) {
      case .valid:
        return .licensed
      case .expired:
        return .denied(message: "License has expired. Contact the seller for a new key.")
      case .appIdMismatch:
        return .denied(message: "License is not valid for this application.")
      case .wrongPlatform:
        return .denied(message: "License is not issued for this iOS bundle identifier.")
      default:
        return .denied(message: "License is invalid. Check your key or contact support.")
      }
    }

    guard let trialStartMs = ensureTrialStarted(nowMs: effectiveNowMs) else {
      return .denied(message: "Could not start Lens24 evaluation on this device.")
    }
    let elapsed = effectiveNowMs - trialStartMs
    if elapsed < 0 || elapsed > Self.trialDurationMs {
      return .denied(
        message: "Lens24 evaluation period ended. Purchase a license and call Lens24f.init(license: ...)."
      )
    }
    return .trial
  }

  private func recordAndClampClock(nowMs: Int64) -> Int64 {
    let lastSeen = Lens24TrialKeychain.readLastSeenMs() ?? nowMs
    let effective = max(nowMs, lastSeen)
    Lens24TrialKeychain.writeLastSeenMs(effective)
    return effective
  }

  private func ensureTrialStarted(nowMs: Int64) -> Int64? {
    if let existing = Lens24TrialKeychain.readTrialStartMs() {
      return existing
    }
    guard Lens24TrialKeychain.writeTrialStartMs(nowMs) else {
      return nil
    }
    return nowMs
  }
}

private enum Lens24TrialKeychain {
  private static let service = "com.vlasentiy.lens24f.license"
  private static let trialAccount = "trial_start_ms"
  private static let lastSeenAccount = "last_seen_ms"

  static func readTrialStartMs() -> Int64? {
    readInt64(account: trialAccount)
  }

  static func writeTrialStartMs(_ ms: Int64) -> Bool {
    writeInt64(ms, account: trialAccount)
  }

  static func readLastSeenMs() -> Int64? {
    readInt64(account: lastSeenAccount)
  }

  static func writeLastSeenMs(_ ms: Int64) {
    writeInt64(ms, account: lastSeenAccount)
  }

  private static func readInt64(account: String) -> Int64? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecReturnData as String: true,
      kSecMatchLimit as String: kSecMatchLimitOne,
    ]
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    guard status == errSecSuccess, let data = item as? Data else {
      return nil
    }
    return String(data: data, encoding: .utf8).flatMap(Int64.init)
  }

  @discardableResult
  private static func writeInt64(_ ms: Int64, account: String) -> Bool {
    let data = Data(String(ms).utf8)
    let deleteQuery: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
    ]
    SecItemDelete(deleteQuery as CFDictionary)

    let addQuery: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecValueData as String: data,
      kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
    ]
    let status = SecItemAdd(addQuery as CFDictionary, nil)
    return status == errSecSuccess
  }
}
