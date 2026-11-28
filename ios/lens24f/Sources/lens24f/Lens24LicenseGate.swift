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
    case .badSignature:
      return "License signature is invalid."
    case .malformed:
      return "License string is malformed."
    }
  }

  func resolveScanAccess(storedLicense: String?, bundleIdentifier: String, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> Lens24ScanAccess {
    if let storedLicense {
      switch Lens24LicenseVerifier.verify(
        token: storedLicense,
        bundleIdentifier: bundleIdentifier,
        nowSeconds: nowMs / 1000
      ) {
      case .valid:
        return .licensed
      case .expired:
        return .denied(message: "License has expired. Contact the seller for a new key.")
      case .appIdMismatch:
        return .denied(message: "License is not valid for this application.")
      default:
        return .denied(message: "License is invalid. Check your key or contact support.")
      }
    }

    let trialStartMs = ensureTrialStarted(nowMs: nowMs)
    if nowMs - trialStartMs > Self.trialDurationMs {
      return .denied(
        message: "Lens24 evaluation period ended. Purchase a license and call Lens24f.init(license: ...)."
      )
    }
    return .trial
  }

  private func ensureTrialStarted(nowMs: Int64) -> Int64 {
    if let existing = Lens24TrialKeychain.readTrialStartMs() {
      return existing
    }
    Lens24TrialKeychain.writeTrialStartMs(nowMs)
    return nowMs
  }
}

private enum Lens24TrialKeychain {
  private static let service = "com.vlasentiy.lens24f.license"
  private static let account = "trial_start_ms"

  static func readTrialStartMs() -> Int64? {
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

  static func writeTrialStartMs(_ ms: Int64) {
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
    SecItemAdd(addQuery as CFDictionary, nil)
  }
}
