import Flutter
import UIKit

public class Lens24fPlugin: NSObject, FlutterPlugin {
  private var pendingResult: FlutterResult?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "lens24f", binaryMessenger: registrar.messenger())
    let instance = Lens24fPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "scanCard":
      scanCard(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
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

    let args = call.arguments as? [String: Any] ?? [:]
    var options = ScanCardViewController.Options()
    if let value = args["scanExpirationDate"] as? Bool { options.scanExpirationDate = value }
    if let value = args["scanCardHolder"] as? Bool { options.scanCardHolder = value }
    if let value = args["vibrationEnabled"] as? Bool { options.vibrationEnabled = value }
    if let value = args["saveCard"] as? Bool { options.saveCard = value }
    options.hint = args["hint"] as? String
    options.toolbarTitle = args["toolbarTitle"] as? String
    options.manualInputButtonText = args["manualInputButtonText"] as? String
    options.bottomHint = args["bottomHint"] as? String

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
}
