import CryptoKit
import Foundation

enum Lens24LicenseStatus {
  case valid
  case malformed
  case badSignature
  case expired
  case appIdMismatch
  case wrongPlatform
}

enum Lens24LicenseVerifier {
  private static let tokenPrefix = "L24.1"
  private static let iosBundleIdPattern =
    #"^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)+$"#

  static func verify(
    token: String,
    bundleIdentifier: String,
    nowSeconds: Int64 = Int64(Date().timeIntervalSince1970),
    publicKeyBytes: Data? = nil
  ) -> Lens24LicenseStatus {
    let parts = token.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
    guard parts.count == 4, "\(parts[0]).\(parts[1])" == tokenPrefix else {
      return .malformed
    }

    guard let payload = base64UrlDecode(parts[2]),
          let signature = base64UrlDecode(parts[3]),
          signature.count == 64
    else {
      return .malformed
    }

    let keyMaterial = publicKeyBytes ?? Lens24LicensePublicKey.bytes
    do {
      let publicKey = try Curve25519.Signing.PublicKey(rawRepresentation: keyMaterial)
      guard publicKey.isValidSignature(signature, for: payload) else {
        return .badSignature
      }
    } catch {
      return .badSignature
    }

    let canonicalJson = String(decoding: payload, as: UTF8.self)
    guard let claims = parseClaims(canonicalJson) else {
      return .malformed
    }

    if let expiresAt = claims.expiresAtSeconds, nowSeconds >= expiresAt {
      return .expired
    }

    guard let licensedBundleId = claims.iosBundleId else {
      return .wrongPlatform
    }
    if licensedBundleId != bundleIdentifier {
      return .appIdMismatch
    }

    return .valid
  }

  private struct Claims {
    let iosBundleId: String?
    let issuedAtSeconds: Int64
    let expiresAtSeconds: Int64?
  }

  private static func parseClaims(_ canonicalJson: String) -> Claims? {
    guard let data = canonicalJson.data(using: .utf8),
          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else {
      return nil
    }

    let ios = json["ios"] as? String
    if let ios, ios.range(of: iosBundleIdPattern, options: .regularExpression) == nil {
      return nil
    }
    guard let issuedAt = int64(from: json["iat"]) else {
      return nil
    }
    let expiresAt: Int64?
    if json.keys.contains("exp") {
      guard let exp = int64(from: json["exp"]) else {
        return nil
      }
      expiresAt = exp
    } else {
      expiresAt = nil
    }

    guard rebuildCanonicalJson(json) == canonicalJson else {
      return nil
    }

    return Claims(iosBundleId: ios, issuedAtSeconds: issuedAt, expiresAtSeconds: expiresAt)
  }

  private static func rebuildCanonicalJson(_ json: [String: Any]) -> String {
    var fields: [String] = []
    if let ios = json["ios"] as? String {
      fields.append("\"ios\":\(jsonQuote(ios))")
    }
    if let android = json["android"] as? String {
      fields.append("\"android\":\(jsonQuote(android))")
    }
    if let iat = int64(from: json["iat"]) {
      fields.append("\"iat\":\(iat)")
    }
    if let exp = int64(from: json["exp"]) {
      fields.append("\"exp\":\(exp)")
    }
    return "{\(fields.joined(separator: ","))}"
  }

  private static func jsonQuote(_ value: String) -> String {
    guard let data = try? JSONEncoder().encode(value),
          let quoted = String(data: data, encoding: .utf8)
    else {
      return "\"\""
    }
    return quoted
  }

  private static func int64(from value: Any?) -> Int64? {
    switch value {
    case let number as Int64:
      return number
    case let number as Int:
      return Int64(number)
    case let number as NSNumber:
      return number.int64Value
    default:
      return nil
    }
  }

  private static func base64UrlDecode(_ value: String) -> Data? {
    var base64 = value
      .replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    let padding = (4 - base64.count % 4) % 4
    if padding > 0 {
      base64 += String(repeating: "=", count: padding)
    }
    return Data(base64Encoded: base64)
  }
}
