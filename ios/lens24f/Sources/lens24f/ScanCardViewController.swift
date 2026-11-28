import AVFoundation
import Lens24
import UIKit

final class ScanCardViewController: UIViewController, Lens24PlatformDelegate {
  struct Options {
    var scanExpirationDate = true
    var scanCardHolder = true
    var vibrationEnabled = true
    var saveCard = false
    var hint: String?
    var toolbarTitle: String?
    var manualInputButtonText: String?
    var bottomHint: String?
  }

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

  private let options: Options
  private let completion: (Outcome) -> Void

  private var recognizer: Lens24?
  private let cameraContainer = UIView()
  private let hintLabel = UILabel()
  private let bottomHintLabel = UILabel()
  private var didFinish = false
  private var didConfigureRecognizer = false
  private var isTorchOn = false
  private var torchBarButtonItem: UIBarButtonItem?

  init(options: Options, completion: @escaping (Outcome) -> Void) {
    self.options = options
    self.completion = completion
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .fullScreen
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    configureNavigation()
    configureLayout()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    view.layoutIfNeeded()

    requestCameraIfNeeded { [weak self] granted in
      DispatchQueue.main.async {
        guard let self else { return }
        if granted {
          if !self.didConfigureRecognizer {
            self.didConfigureRecognizer = true
            self.configureRecognizer()
          }
          self.view.layoutIfNeeded()
          self.recognizer?.startCamera()
          if self.isTorchOn {
            self.recognizer?.turnTorch(on: true, withValue: 1.0)
          }
        } else {
          self.finish(.failed("Camera permission denied."))
        }
      }
    }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    if Thread.isMainThread {
      recognizer?.stopCamera()
    } else {
      DispatchQueue.main.async { [weak self] in
        self?.recognizer?.stopCamera()
      }
    }
  }

  // MARK: - Lens24PlatformDelegate

  /// Must be @objc so ObjC `respondsToSelector:` sees this optional protocol method.
  @objc func lens24(_ lens24: Lens24, torchStatusDidChange isOn: Bool) {
    applyTorchUI(isOn: isOn)
  }

  func lens24(_ lens24: Lens24, didRecognize result: Lens24Result) {
    let handleResult = { [weak self] in
      guard let self, !self.didFinish else { return }

      // Async mode sets isCompleted when text fields are done; sync mode waits for grabCardImage too.
      if !self.options.saveCard {
        guard result.isCompleted else { return }
      }

      let number = result.recognizedNumber?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      guard !number.isEmpty else { return }

      var expiration: String?
      if let month = result.recognizedExpireDateMonth,
         let year = result.recognizedExpireDateYear,
         !month.isEmpty,
         !year.isEmpty
      {
        expiration = "\(month)/\(year)"
      }

      let holder = result.recognizedHolderName?.trimmingCharacters(in: .whitespacesAndNewlines)

      var cardImageBase64: String?
      if self.options.saveCard {
        let cardImage = result.image ?? (result.dictionary[WOCardImage] as? UIImage)
        cardImageBase64 = CardImageEncoder.base64JPEG(from: cardImage)
      }

      self.finish(
        .success(
          cardNumber: number,
          cardHolderName: (holder?.isEmpty == false) ? holder : nil,
          expirationDate: expiration,
          cardImageBase64: cardImageBase64
        )
      )
    }

    if Thread.isMainThread {
      handleResult()
    } else {
      DispatchQueue.main.async(execute: handleResult)
    }
  }

  // MARK: - Private

  private func configureNavigation() {
    title = options.toolbarTitle ?? "Scan card"
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .cancel,
      target: self,
      action: #selector(cancelTapped)
    )

    var rightItems: [UIBarButtonItem] = []

    // First item is rightmost — keep manual input trailing when present.
    if let manualText = options.manualInputButtonText, !manualText.isEmpty {
      rightItems.append(
        UIBarButtonItem(
          title: manualText,
          style: .plain,
          target: self,
          action: #selector(manualInputTapped)
        )
      )
    }

    if deviceHasTorch {
      let torchItem = UIBarButtonItem(
        image: torchIcon(isOn: false),
        style: .plain,
        target: self,
        action: #selector(torchTapped)
      )
      torchItem.accessibilityLabel = "Turn torch on"
      torchBarButtonItem = torchItem
      rightItems.append(torchItem)
    }

    navigationItem.rightBarButtonItems = rightItems.isEmpty ? nil : rightItems
  }

  private var deviceHasTorch: Bool {
    AVCaptureDevice.default(for: .video)?.hasTorch == true
  }

  private func torchIcon(isOn: Bool) -> UIImage? {
    let name = isOn ? "flashlight.on.fill" : "flashlight.off.fill"
    let config = UIImage.SymbolConfiguration(scale: .large)
    return UIImage(systemName: name, withConfiguration: config)
  }

  private func applyTorchUI(isOn: Bool) {
    isTorchOn = isOn
    let image = torchIcon(isOn: isOn)
    torchBarButtonItem?.image = image
    torchBarButtonItem?.accessibilityLabel = isOn ? "Turn torch off" : "Turn torch on"
    // UIBarButtonItem.image updates are unreliable in place; refresh right items.
    if let items = navigationItem.rightBarButtonItems {
      navigationItem.rightBarButtonItems = items
    }
  }

  private func setTorchEnabled(_ enabled: Bool) {
    recognizer?.turnTorch(on: enabled, withValue: enabled ? 1.0 : 0.0)
    applyTorchUI(isOn: enabled)
  }

  private func configureLayout() {
    cameraContainer.translatesAutoresizingMaskIntoConstraints = false
    cameraContainer.backgroundColor = .black
    view.addSubview(cameraContainer)

    hintLabel.translatesAutoresizingMaskIntoConstraints = false
    hintLabel.textColor = .white
    hintLabel.textAlignment = .center
    hintLabel.numberOfLines = 0
    hintLabel.font = .preferredFont(forTextStyle: .callout)
    hintLabel.text = options.hint
    hintLabel.isHidden = (options.hint ?? "").isEmpty
    view.addSubview(hintLabel)

    bottomHintLabel.translatesAutoresizingMaskIntoConstraints = false
    bottomHintLabel.textColor = .white.withAlphaComponent(0.85)
    bottomHintLabel.textAlignment = .center
    bottomHintLabel.numberOfLines = 0
    bottomHintLabel.font = .preferredFont(forTextStyle: .footnote)
    bottomHintLabel.text = options.bottomHint
    bottomHintLabel.isHidden = (options.bottomHint ?? "").isEmpty
    view.addSubview(bottomHintLabel)

    let guide = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      hintLabel.topAnchor.constraint(equalTo: guide.topAnchor, constant: 12),
      hintLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
      hintLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),

      cameraContainer.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 12),
      cameraContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      cameraContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      cameraContainer.bottomAnchor.constraint(equalTo: bottomHintLabel.topAnchor, constant: -12),

      bottomHintLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
      bottomHintLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
      bottomHintLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
    ])
  }

  private func configureRecognizer() {
    var mode: Lens24DataMode = .number
    if options.scanExpirationDate {
      mode.insert(.date)
    }
    if options.scanCardHolder {
      mode.insert(.name)
    }
    if options.saveCard {
      mode.insert(.grabCardImage)
    }

    // Sync mode waits for grabCardImage before the final callback; async is faster without it.
    let resultMode: Lens24ResultMode = options.saveCard ? .sync : .async

    recognizer = Lens24(
      delegate: self,
      recognizerMode: mode,
      resultMode: resultMode,
      container: cameraContainer,
      frameColor: .systemGreen
    )
    recognizer?.vibrationEnabled = options.vibrationEnabled
  }

  private func requestCameraIfNeeded(completion: @escaping (Bool) -> Void) {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
      completion(true)
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video, completionHandler: completion)
    default:
      completion(false)
    }
  }

  @objc private func cancelTapped() {
    finish(.cancelled)
  }

  @objc private func manualInputTapped() {
    finish(.manualInput)
  }

  @objc private func torchTapped() {
    setTorchEnabled(!isTorchOn)
  }

  private func finish(_ outcome: Outcome) {
    guard !didFinish else { return }
    didFinish = true
    if isTorchOn {
      setTorchEnabled(false)
    }
    recognizer?.stopCamera()
    recognizer = nil

    let dismissBlock = { [weak self] in
      guard let self else { return }
      let presenter = self.navigationController ?? self
      presenter.dismiss(animated: true) { [completion] in
        completion(outcome)
      }
    }

    if Thread.isMainThread {
      dismissBlock()
    } else {
      DispatchQueue.main.async(execute: dismissBlock)
    }
  }
}
