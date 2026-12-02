#if targetEnvironment(simulator)
import UIKit

enum SimulatorScanSheet {
  enum Outcome {
    case success(
      cardNumber: String,
      cardHolderName: String?,
      expirationDate: String?,
      cardImageBase64: String?
    )
    case cancelled
    case manualInput
    case failed(String)
  }

  struct Options {
    var scanExpirationDate = true
    var scanCardHolder = true
    var saveCard = false
  }

  static func present(
    from presenter: UIViewController,
    options: Options,
    completion: @escaping (Outcome) -> Void
  ) {
    let sheet = UIAlertController(
      title: "Lens24 Simulator: pick a scan result",
      message: "Real card scanning requires a physical iPhone.",
      preferredStyle: .actionSheet
    )

    sheet.addAction(UIAlertAction(title: "Success (test card)", style: .default) { _ in
      let holder = options.scanCardHolder ? "SIMULATOR TEST" : nil
      let expiry = options.scanExpirationDate ? "12/30" : nil
      var imageB64: String?
      if options.saveCard {
        imageB64 = makePlaceholderCardImageBase64()
      }
      completion(.success(cardNumber: "4242424242424242", cardHolderName: holder, expirationDate: expiry, cardImageBase64: imageB64))
    })
    sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
      completion(.cancelled)
    })
    sheet.addAction(UIAlertAction(title: "Manual input", style: .default) { _ in
      completion(.manualInput)
    })
    sheet.addAction(UIAlertAction(title: "Error", style: .destructive) { _ in
      completion(.failed("Simulated scan error"))
    })

    if let pop = sheet.popoverPresentationController {
      pop.sourceView = presenter.view
      pop.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
    }
    presenter.present(sheet, animated: true)
  }

  private static func makePlaceholderCardImageBase64() -> String? {
    let size = CGSize(width: 320, height: 200)
    UIGraphicsBeginImageContextWithOptions(size, true, 1)
    defer { UIGraphicsEndImageContext() }
    UIColor.darkGray.setFill()
    UIRectFill(CGRect(origin: .zero, size: size))
    let attrs: [NSAttributedString.Key: Any] = [
      .font: UIFont.boldSystemFont(ofSize: 22),
      .foregroundColor: UIColor.white,
    ]
    let text = "SIMULATOR"
    let rect = CGRect(x: 16, y: size.height / 2 - 14, width: size.width - 32, height: 28)
    text.draw(in: rect, withAttributes: attrs)
  guard let image = UIGraphicsGetImageFromCurrentImageContext(),
        let data = image.pngData()
  else { return nil }
    return data.base64EncodedString()
  }
}
#endif