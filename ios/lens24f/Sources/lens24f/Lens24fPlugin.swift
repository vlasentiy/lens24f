import Flutter
import Lens24
import UIKit

public class Lens24fPlugin: NSObject, FlutterPlugin {
  private var pendingResult: FlutterResult?
  /// Retries on the next main run loop while the prior scan tears down AVFoundation (no fixed delay).
  private static let maxCameraIdlePresentWaits = 500

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "lens24f", binaryMessenger: registrar.messenger())
    let instance = Lens24fPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initLicense":
      initLicense(call: call, result: result)
    case "scanCard":
      scanCard(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func initLicense(call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    if args["license"] == nil || args["license"] is NSNull {
      do {
        try Lens24.setLicenseKey(nil)
        result(nil)
      } catch {
        result(licenseFlutterError(from: error, fallbackCode: "invalid_license"))
      }
      return
    }
    if let license = args["license"] as? String {
      let trimmed = license.trimmingCharacters(in: .whitespacesAndNewlines)
      do {
        try Lens24.setLicenseKey(trimmed.isEmpty ? nil : trimmed)
        result(nil)
      } catch {
        result(licenseFlutterError(from: error, fallbackCode: "invalid_license"))
      }
      return
    }
    result(
      FlutterError(
        code: "invalid_license",
        message: "License must be a string.",
        details: nil
      )
    )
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

    if presenter is ScanNavigationController
      || presenter.navigationController is ScanNavigationController
    {
      result(
        FlutterError(
          code: "already_scanning",
          message: "A card scan is already in progress.",
          details: nil
        )
      )
      return
    }

    let args = call.arguments as? [String: Any] ?? [:]

    #if targetEnvironment(simulator)
    var simOptions = SimulatorScanSheet.Options()
    if let value = args["scanExpirationDate"] as? Bool { simOptions.scanExpirationDate = value }
    if let value = args["scanCardHolder"] as? Bool { simOptions.scanCardHolder = value }
    if let value = args["saveCard"] as? Bool { simOptions.saveCard = value }
    pendingResult = result
    SimulatorScanSheet.present(from: presenter, options: simOptions) { [weak self] outcome in
      self?.completeSimulator(outcome)
    }
    return
    #endif

    do {
      try Lens24.verifyScanAccess()
    } catch {
      result(licenseFlutterError(from: error, fallbackCode: "license_required"))
      return
    }

    var options = ScanCardViewController.Options()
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
    presentScanWhenCameraIdle(from: presenter, options: options, idleWaits: 0)
  }

  private func presentScanWhenCameraIdle(
    from presenter: UIViewController,
    options: ScanCardViewController.Options,
    idleWaits: Int
  ) {
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      guard let pendingResult = self.pendingResult else { return }

      if !Lens24.isGlobalCameraSessionIdle() {
        if idleWaits >= Self.maxCameraIdlePresentWaits {
          self.pendingResult = nil
          pendingResult(
            FlutterError(
              code: "camera_unavailable",
              message: "The camera is still closing from the previous scan. Try again.",
              details: nil
            )
          )
          return
        }
        self.presentScanWhenCameraIdle(from: presenter, options: options, idleWaits: idleWaits + 1)
        return
      }

      let scanner = ScanCardViewController(options: options) { [weak self] outcome in
        self?.complete(outcome)
      }
      let navigation = ScanNavigationController(rootViewController: scanner)
      navigation.modalPresentationStyle = .fullScreen
      presenter.present(navigation, animated: true)
      if navigation.presentingViewController == nil {
        self.pendingResult = nil
        pendingResult(
          FlutterError(
            code: "no_activity",
            message: "Unable to present the scanner.",
            details: nil
          )
        )
      }
    }
  }

  private func licenseFlutterError(from error: Error, fallbackCode: String) -> FlutterError {
    let nsError = error as NSError
    let code = Lens24BridgeError.flutterCode(for: error, fallback: fallbackCode)
    return FlutterError(
      code: code,
      message: nsError.localizedDescription,
      details: nil
    )
  }

  #if targetEnvironment(simulator)
  private func completeSimulator(_ outcome: SimulatorScanSheet.Outcome) {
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
        payload["cardImageBase64"] = cardImageBase64
      }
      result(payload)
    case .cancelled:
      result(FlutterError(code: "cancelled", message: "Card scan was cancelled.", details: nil))
    case .manualInput:
      result(FlutterError(code: "manual_input", message: "Card scan was cancelled.", details: nil))
    case let .failed(message):
      result(FlutterError(code: "scan_failed", message: message, details: nil))
    }
  }
  #endif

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
    case .cameraPermissionDenied:
      result(
        FlutterError(
          code: "camera_permission_denied",
          message: "Camera permission denied.",
          details: nil
        )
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
    while let current = top, current.isBeingDismissed {
      top = current.presentingViewController
    }
    guard let top, top.viewIfLoaded?.window != nil else { return nil }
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

private final class ScanNavigationController: UINavigationController {
  override var childForStatusBarStyle: UIViewController? {
    topViewController
  }
}
