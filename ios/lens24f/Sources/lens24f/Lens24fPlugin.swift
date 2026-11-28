import Flutter
import UIKit

public class Lens24fPlugin: NSObject, FlutterPlugin {
  private var pendingResult: FlutterResult?
  private var storedLicense: String?
  private let licenseGate = Lens24LicenseGate()

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "lens24f", binaryMessenger: registrar.messenger())
    let instance = Lens24fPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "initLicense":
      initLicense(call: call, result: result)
    case "scanCard":
      scanCard(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func initLicense(call: FlutterMethodCall, result: @escaping FlutterResult) {
    let bundleId = Bundle.main.bundleIdentifier ?? ""
    let args = call.arguments as? [String: Any] ?? [:]
    if args["license"] == nil || args["license"] is NSNull {
      storedLicense = nil
    } else if let license = args["license"] as? String {
      let trimmed = license.trimmingCharacters(in: .whitespacesAndNewlines)
      if trimmed.isEmpty {
        storedLicense = nil
      } else if let error = licenseGate.validateInitLicense(trimmed, bundleIdentifier: bundleId) {
        result(
          FlutterError(
            code: "invalid_license",
            message: error,
            details: nil
          )
        )
        return
      } else {
        storedLicense = trimmed
      }
    } else {
      result(
        FlutterError(
          code: "invalid_license",
          message: "License must be a string.",
          details: nil
        )
      )
      return
    }
    result(nil)
  }

  private func scanCard(call: FlutterMethodCall, result: @escaping FlutterResult) {
    if pendingResult != nil {
      result(
        FlutterError(
          code: "already_scanning",
          message: "A card scan is already in progress.",
          details: nil
        )
      )
      return
    }

    guard let presenter = Self.topViewController() else {
      result(
        FlutterError(
          code: "no_activity",
          message: "Unable to find a view controller to present the scanner.",
          details: nil
        )
      )
      return
    }

    let bundleId = Bundle.main.bundleIdentifier ?? ""
    let access = licenseGate.resolveScanAccess(
      storedLicense: storedLicense,
      bundleIdentifier: bundleId
    )
    let showWatermark: Bool
    switch access {
    case .denied(let message):
      result(
        FlutterError(
          code: "license_required",
          message: message,
          details: nil
        )
      )
      return
    case .licensed:
      showWatermark = false
    case .trial:
      showWatermark = true
    }

    let args = call.arguments as? [String: Any] ?? [:]
    var options = ScanCardViewController.Options()
    options.showEvaluationWatermark = showWatermark
    if let value = args["scanExpirationDate"] as? Bool { options.scanExpirationDate = value }
    if let value = args["scanCardHolder"] as? Bool { options.scanCardHolder = value }
    if let value = args["vibrationEnabled"] as? Bool { options.vibrationEnabled = value }
    if let value = args["saveCard"] as? Bool { options.saveCard = value }
    options.hint = args["hint"] as? String
    options.toolbarTitle = args["toolbarTitle"] as? String
    options.manualInputButtonText = args["manualInputButtonText"] as? String
    options.bottomHint = args["bottomHint"] as? String
    options.frameColor = Self.color(fromARGB: args["frameColor"])

    pendingResult = result
    let scanner = ScanCardViewController(options: options) { [weak self] outcome in
      self?.complete(outcome)
    }
    let navigation = UINavigationController(rootViewController: scanner)
    navigation.modalPresentationStyle = .fullScreen
    presenter.present(navigation, animated: true)
  }

  private func complete(_ outcome: ScanCardViewController.Outcome) {
    guard let result = pendingResult else { return }
    pendingResult = nil

    switch outcome {
    case let .success(cardNumber, cardHolderName, expirationDate, cardImageBase64):
      var payload: [String: Any] = [
        "cardNumber": cardNumber,
        "cardHolderName": cardHolderName as Any,
        "expirationDate": expirationDate as Any,
      ]
      if let cardImageBase64 {
        // Plain base64 JPEG string — decode in Flutter with base64Decode + Image.memory.
        payload["cardImageBase64"] = cardImageBase64
      }
      result(payload)
    case .cancelled:
      result(
        FlutterError(code: "cancelled", message: "Card scan was cancelled.", details: nil)
      )
    case .manualInput:
      result(
        FlutterError(code: "manual_input", message: "Card scan was cancelled.", details: nil)
      )
    case let .failed(message):
      result(FlutterError(code: "scan_failed", message: message, details: nil))
    }
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes
      .flatMap(\.windows)
      .first { $0.isKeyWindow } ?? scenes.first?.windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  /// Accepts Flutter `Color.toARGB32()` as `Int` / `NSNumber`.
  private static func color(fromARGB value: Any?) -> UIColor? {
    let argb: UInt32?
    if let number = value as? NSNumber {
      argb = number.uint32Value
    } else if let int = value as? Int {
      argb = UInt32(bitPattern: Int32(truncatingIfNeeded: int))
    } else {
      argb = nil
    }
    guard let argb else { return nil }
    let a = CGFloat((argb >> 24) & 0xFF) / 255
    let r = CGFloat((argb >> 16) & 0xFF) / 255
    let g = CGFloat((argb >> 8) & 0xFF) / 255
    let b = CGFloat(argb & 0xFF) / 255
    return UIColor(red: r, green: g, blue: b, alpha: a)
  }
}
