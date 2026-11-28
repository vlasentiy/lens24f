import Foundation

/// Lens24.h `Lens24ErrorCode` values. Vendored Lens24 does not always expose the
/// NS_ERROR_ENUM type to Swift; use stable numeric codes from the public header.
enum Lens24BridgeError {
  /// Matches `Lens24ErrorDomain` in lens24i (`Lens24.mm`).
  static let errorDomain = "com.walletone.ios.Lens24.ErrorDomain"
  static let licenseInvalidCode = 4
  static let licenseRequiredCode = 5

  static func flutterCode(for error: Error, fallback: String) -> String {
    let nsError = error as NSError
    guard nsError.domain == errorDomain else { return fallback }
    switch nsError.code {
    case licenseInvalidCode:
      return "invalid_license"
    case licenseRequiredCode:
      return "license_required"
    default:
      return fallback
    }
  }

  static func isLicenseRequired(_ error: NSError) -> Bool {
    error.domain == errorDomain && error.code == licenseRequiredCode
  }
}
