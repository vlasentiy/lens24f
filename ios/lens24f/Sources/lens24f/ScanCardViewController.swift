import AVFoundation
import Lens24
import UIKit

/// Lens24 `WOCardImage` value (`Lens24.mm`). String key avoids requiring `_WOCardImage` at dyld time.
private let lens24AlignedCardImageKey = "AlignedCardImage"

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
    /// ARGB scanning-frame tint. Nil → SDK default `#8DC641`.
    var frameColor: UIColor?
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
    case cameraPermissionDenied
    case failed(String)
  }

  private let options: Options
  private let completion: (Outcome) -> Void

  private var recognizer: Lens24?
  private let cameraContainer = UIView()
  private var hintLabel: UILabel?
  private var bottomHintLabel: UILabel?
  private let manualInputButton = UIButton(type: .system)
  private var didFinish = false
  /// Bumped in `viewWillDisappear` so async camera-start work from a prior appearance is ignored.
  private var cameraAppearanceGeneration = 0
  private var didStartCameraThisAppearance = false
  private var isTorchOn = false
  private var torchBarButtonItem: UIBarButtonItem?
  private var dimOverlayView: ScanDimOverlayView?
  private var hintBottomConstraint: NSLayoutConstraint?
  private var bottomHintTopConstraint: NSLayoutConstraint?
  private weak var scanFrameView: UIView?
  /// Retries hint install until Lens24's async `positionUIEdges` gives the frame a real size.
  private var hintInstallRetryWorkItem: DispatchWorkItem?
  private var appSwitcherCoverView: UIView?
  private var appSwitcherObservers: [NSObjectProtocol] = []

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
    installAppSwitcherPrivacyObservers()
  }

  deinit {
    tearDownAppSwitcherPrivacyObservers()
    if !didFinish {
      completion(.cancelled)
    }
  }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    .lightContent
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    applyScannerNavigationBarAppearance()
    setNeedsStatusBarAppearanceUpdate()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    view.layoutIfNeeded()

    let appearanceGeneration = cameraAppearanceGeneration
    requestCameraIfNeeded { [weak self] granted in
      DispatchQueue.main.async { [weak self] in
        guard let self else { return }
        guard !self.didFinish else { return }
        guard self.cameraAppearanceGeneration == appearanceGeneration else { return }
        guard self.view.window != nil else { return }
        if granted {
          guard !self.didStartCameraThisAppearance else { return }
          self.didStartCameraThisAppearance = true
          if self.recognizer == nil {
            self.configureRecognizer()
          }
          self.view.layoutIfNeeded()
          let startGeneration = appearanceGeneration
          let activeRecognizer = self.recognizer
          DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            guard !self.didFinish, self.cameraAppearanceGeneration == startGeneration else { return }
            guard self.view.window != nil else { return }
            activeRecognizer?.startCamera()
            self.scheduleScanOverlayHintsInstall()
            if self.isTorchOn {
              self.recognizer?.turnTorch(on: true, withValue: 1.0)
            }
          }
        } else {
          self.finish(.cameraPermissionDenied)
        }
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    installDimOverlayIfNeeded()
    updateScanOverlayHints()
  }

  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    guard !didFinish else { return }
    let presenter = navigationController ?? self
    if presenter.isBeingDismissed || isBeingDismissed {
      completeWithoutDismiss(.cancelled)
    }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    cameraAppearanceGeneration += 1
    didStartCameraThisAppearance = false
    hintInstallRetryWorkItem?.cancel()
    hintInstallRetryWorkItem = nil
    dimOverlayView?.removeFromSuperview()
    dimOverlayView = nil
    hintLabel?.removeFromSuperview()
    hintLabel = nil
    hintBottomConstraint = nil
    bottomHintLabel?.removeFromSuperview()
    bottomHintLabel = nil
    bottomHintTopConstraint = nil
    scanFrameView = nil
    let recognizerToStop = recognizer
    recognizer = nil
    if Thread.isMainThread {
      recognizerToStop?.stopCamera()
    } else {
      DispatchQueue.main.sync {
        recognizerToStop?.stopCamera()
      }
    }
  }

  // MARK: - Lens24PlatformDelegate

  /// Must be @objc so ObjC `respondsToSelector:` sees this optional protocol method.
  @objc func lens24(_ lens24: Lens24, torchStatusDidChange isOn: Bool) {
    applyTorchUI(isOn: isOn)
  }

  func lens24(_ lens24: Lens24, didFailWithError error: NSError) {
    let message = error.localizedDescription
    if Lens24BridgeError.isLicenseRequired(error) {
      finish(.failed(message))
      return
    }
    finish(.failed(message))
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
        let cardImage = result.image ?? (result.dictionary[lens24AlignedCardImageKey] as? UIImage)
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

  private func installAppSwitcherPrivacyObservers() {
    let center = NotificationCenter.default
    let resign = center.addObserver(
      forName: UIApplication.willResignActiveNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.showAppSwitcherCover()
    }
    let active = center.addObserver(
      forName: UIApplication.didBecomeActiveNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.hideAppSwitcherCover()
    }
    appSwitcherObservers = [resign, active]
  }

  private func tearDownAppSwitcherPrivacyObservers() {
    let center = NotificationCenter.default
    appSwitcherObservers.forEach { center.removeObserver($0) }
    appSwitcherObservers = []
    hideAppSwitcherCover()
  }

  private func showAppSwitcherCover() {
    guard appSwitcherCoverView == nil else { return }
    let cover = UIView(frame: view.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.backgroundColor = .black
    cover.isAccessibilityElement = false
    view.addSubview(cover)
    appSwitcherCoverView = cover
  }

  private func hideAppSwitcherCover() {
    appSwitcherCoverView?.removeFromSuperview()
    appSwitcherCoverView = nil
  }

  private func applyScannerNavigationBarAppearance() {
    let appearance = UINavigationBarAppearance()
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = .black
    appearance.shadowColor = .clear
    appearance.titleTextAttributes = [
      .foregroundColor: UIColor.white,
      .font: UIFont.preferredFont(forTextStyle: .headline),
    ]

    navigationItem.standardAppearance = appearance
    navigationItem.scrollEdgeAppearance = appearance
    navigationItem.compactAppearance = appearance

    navigationController?.navigationBar.tintColor = .white
    navigationController?.navigationBar.barStyle = .black
  }

  private func configureNavigation() {
    title = options.toolbarTitle ?? "Scan card"
    let backItem = UIBarButtonItem(
      image: UIImage(systemName: "chevron.backward"),
      style: .plain,
      target: self,
      action: #selector(cancelTapped)
    )
    backItem.accessibilityLabel = "Back"
    navigationItem.leftBarButtonItem = backItem

    guard deviceHasTorch else {
      navigationItem.rightBarButtonItems = nil
      return
    }

    let torchItem = UIBarButtonItem(
      image: torchIcon(isOn: false),
      style: .plain,
      target: self,
      action: #selector(torchTapped)
    )
    torchItem.accessibilityLabel = "Turn torch on"
    torchBarButtonItem = torchItem
    navigationItem.rightBarButtonItem = torchItem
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

  private func configureManualInputButton(title: String, visible: Bool) {
    manualInputButton.translatesAutoresizingMaskIntoConstraints = false

    var config: UIButton.Configuration
    if #available(iOS 26.0, *) {
      // Liquid Glass — clear variant reads better over live camera.
      config = .clearGlass()
    } else {
      // Pre–Liquid Glass: blur material approximates the same floating control.
      config = .filled()
      config.baseBackgroundColor = .clear
      config.background.visualEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
      config.background.strokeColor = UIColor.white.withAlphaComponent(0.28)
      config.background.strokeWidth = 1
      config.background.cornerRadius = 12
    }

    config.title = title
    config.baseForegroundColor = .white
    config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
    config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
      var outgoing = incoming
      outgoing.font = UIFont.preferredFont(forTextStyle: .headline)
      return outgoing
    }
    manualInputButton.configuration = config
    manualInputButton.configurationUpdateHandler = nil

    manualInputButton.isHidden = !visible
    manualInputButton.removeTarget(self, action: #selector(manualInputTapped), for: .touchUpInside)
    manualInputButton.addTarget(self, action: #selector(manualInputTapped), for: .touchUpInside)
  }

  private func configureLayout() {
    cameraContainer.translatesAutoresizingMaskIntoConstraints = false
    cameraContainer.backgroundColor = .black
    view.addSubview(cameraContainer)

    let manualText = options.manualInputButtonText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let showsManualInput = !manualText.isEmpty
    configureManualInputButton(title: manualText, visible: showsManualInput)
    view.addSubview(manualInputButton)

    let guide = view.safeAreaLayoutGuide
    var constraints: [NSLayoutConstraint] = [
      cameraContainer.topAnchor.constraint(equalTo: guide.topAnchor),
      cameraContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      cameraContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ]

    if showsManualInput {
      constraints.append(contentsOf: [
        manualInputButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
        manualInputButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
        manualInputButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
        manualInputButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
        cameraContainer.bottomAnchor.constraint(equalTo: manualInputButton.topAnchor, constant: -12),
      ])
    } else {
      constraints.append(
        cameraContainer.bottomAnchor.constraint(equalTo: guide.bottomAnchor)
      )
    }

    NSLayoutConstraint.activate(constraints)
  }

  private func installDimOverlayIfNeeded() {
    guard !didFinish else { return }
    guard let previewRoot = cameraContainer.subviews.first else { return }

    if previewRoot.subviews.contains(where: { NSStringFromClass(type(of: $0)).contains("WOScanDimOverlay") }) {
      installScanOverlayHintsIfNeeded()
      return
    }

    guard let frameView = findScanFrameView(in: previewRoot) else { return }
    scanFrameView = frameView

    if let dimOverlayView, dimOverlayView.superview == previewRoot {
      dimOverlayView.updateForScanAreaLayout()
      installScanOverlayHintsIfNeeded()
      return
    }

    let overlay = ScanDimOverlayView()
    previewRoot.insertSubview(overlay, belowSubview: frameView)
    NSLayoutConstraint.activate([
      overlay.topAnchor.constraint(equalTo: previewRoot.topAnchor),
      overlay.leadingAnchor.constraint(equalTo: previewRoot.leadingAnchor),
      overlay.trailingAnchor.constraint(equalTo: previewRoot.trailingAnchor),
      overlay.bottomAnchor.constraint(equalTo: previewRoot.bottomAnchor),
    ])
    overlay.bindToScanAreaView(frameView)
    dimOverlayView = overlay
    installScanOverlayHintsIfNeeded()
  }

  private func resolvedScanFrameInView() -> (frameView: UIView, frameInView: CGRect)? {
    guard cameraContainer.subviews.first != nil else { return nil }

    let frameView: UIView?
    if let scanFrameView {
      frameView = scanFrameView
    } else if let previewRoot = cameraContainer.subviews.first {
      frameView = findScanFrameView(in: previewRoot)
    } else {
      frameView = nil
    }
    guard let frameView else { return nil }
    scanFrameView = frameView

    let frameInView = frameView.convert(frameView.bounds, to: view)
    guard frameInView.width >= 1, frameInView.height >= 1 else { return nil }
    return (frameView, frameInView)
  }

  private func makeScanOverlayHintLabel(text: String, font: UIFont) -> UILabel {
    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.textColor = .white
    label.textAlignment = .center
    label.numberOfLines = 0
    label.font = font
    label.text = text
    label.isUserInteractionEnabled = false
    label.layer.shadowColor = UIColor.black.cgColor
    label.layer.shadowOpacity = 0.55
    label.layer.shadowRadius = 2
    label.layer.shadowOffset = CGSize(width: 0, height: 1)
    view.insertSubview(label, aboveSubview: cameraContainer)
    return label
  }

  private var wantsHintLabel: Bool {
    !(options.hint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "").isEmpty
  }

  private var wantsBottomHintLabel: Bool {
    !(options.bottomHint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "").isEmpty
  }

  private var areRequestedHintsInstalled: Bool {
    (!wantsHintLabel || hintLabel != nil) && (!wantsBottomHintLabel || bottomHintLabel != nil)
  }

  /// Lens24 sizes the scan frame in async `positionUIEdges`; that does not always
  /// trigger VC `viewDidLayoutSubviews`, so retry until the frame has a real size.
  private func scheduleScanOverlayHintsInstall(attempt: Int = 0) {
    hintInstallRetryWorkItem?.cancel()
    hintInstallRetryWorkItem = nil

    guard !didFinish else { return }

    view.layoutIfNeeded()
    installDimOverlayIfNeeded()

    if !wantsHintLabel && !wantsBottomHintLabel {
      return
    }
    if areRequestedHintsInstalled {
      return
    }

    // ~2s worst case: immediate + next-runloop, then 50ms steps.
    guard attempt < 40 else { return }

    let work = DispatchWorkItem { [weak self] in
      self?.scheduleScanOverlayHintsInstall(attempt: attempt + 1)
    }
    hintInstallRetryWorkItem = work
    // attempt 0 → next run loop (after Lens24 `positionUIEdges`); then 50ms.
    let delay: TimeInterval = attempt == 0 ? 0 : 0.05
    DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
  }

  /// Creates overlay hints only after the camera preview / scan frame exists.
  private func installScanOverlayHintsIfNeeded() {
    guard let resolved = resolvedScanFrameInView() else { return }
    let frameInView = resolved.frameInView
    let guide = view.safeAreaLayoutGuide

    let hintText = options.hint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !hintText.isEmpty, hintLabel == nil {
      let label = makeScanOverlayHintLabel(
        text: hintText,
        font: .preferredFont(forTextStyle: .callout)
      )
      let bottom = label.bottomAnchor.constraint(equalTo: view.topAnchor, constant: frameInView.minY - 12)
      hintBottomConstraint = bottom
      NSLayoutConstraint.activate([
        bottom,
        label.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
        label.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),
      ])
      hintLabel = label
    }

    let bottomHintText = options.bottomHint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !bottomHintText.isEmpty, bottomHintLabel == nil {
      let label = makeScanOverlayHintLabel(
        text: bottomHintText,
        font: .preferredFont(forTextStyle: .callout)
      )
      let top = label.topAnchor.constraint(equalTo: view.topAnchor, constant: frameInView.maxY + 12)
      bottomHintTopConstraint = top
      NSLayoutConstraint.activate([
        top,
        label.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
        label.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),
      ])
      bottomHintLabel = label
    }

    updateScanOverlayHints()
  }

  private func updateScanOverlayHints() {
    guard let frameInView = resolvedScanFrameInView()?.frameInView else { return }

    if let hintLabel {
      hintBottomConstraint?.constant = frameInView.minY - 12
      view.insertSubview(hintLabel, aboveSubview: cameraContainer)
    }
    if let bottomHintLabel {
      bottomHintTopConstraint?.constant = frameInView.maxY + 12
      view.insertSubview(bottomHintLabel, aboveSubview: cameraContainer)
    }
  }

  private func findScanFrameView(in root: UIView) -> UIView? {
    for subview in root.subviews {
      let className = NSStringFromClass(type(of: subview))
      if className.contains("WOScanDimOverlay") || subview is ScanDimOverlayView {
        continue
      }
      if let imageView = subview as? UIImageView, imageView.image != nil {
        return imageView
      }
      if let found = findScanFrameView(in: subview) {
        return found
      }
    }
    return nil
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

    let frameColor =
      options.frameColor
      ?? UIColor(red: 0x8D / 255.0, green: 0xC6 / 255.0, blue: 0x41 / 255.0, alpha: 1)

    recognizer = Lens24(
      delegate: self,
      recognizerMode: mode,
      resultMode: resultMode,
      container: cameraContainer,
      frameColor: frameColor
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
    tearDownAppSwitcherPrivacyObservers()
    hintInstallRetryWorkItem?.cancel()
    hintInstallRetryWorkItem = nil
    if isTorchOn {
      setTorchEnabled(false)
    }
    let recognizerToStop = recognizer
    recognizer = nil
    recognizerToStop?.stopCamera()

    let dismissBlock = { [weak self] in
      guard let self else { return }
      let presenter = self.navigationController ?? self
      if presenter.presentingViewController == nil {
        self.completion(outcome)
        return
      }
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

  /// Completes the scan when the UI was dismissed without calling `finish` (e.g. host app).
  private func completeWithoutDismiss(_ outcome: Outcome) {
    guard !didFinish else { return }
    didFinish = true
    tearDownAppSwitcherPrivacyObservers()
    hintInstallRetryWorkItem?.cancel()
    hintInstallRetryWorkItem = nil
    if isTorchOn {
      setTorchEnabled(false)
    }
    let recognizerToStop = recognizer
    recognizer = nil
    recognizerToStop?.stopCamera()
    completion(outcome)
  }
}

// MARK: - Scan dim overlay (mirrors Lens24 WOScanDimOverlayView / WOFrameLayout)

private enum ScanFrameLayout {
  static let portraitFrameAssetWidth: CGFloat = 1023
  static let portraitFrameBorderWidth: CGFloat = 15
  static let portraitFrameInnerCornerRadius: CGFloat = 0
  static let dimAlpha: CGFloat = 0.55

  static func scanFrameBorderWidth(for scanAreaSize: CGSize) -> CGFloat {
    guard scanAreaSize.width > 0 else { return 0 }
    return scanAreaSize.width * (portraitFrameBorderWidth / portraitFrameAssetWidth)
  }

  static func scanFrameCornerRadius(for scanAreaSize: CGSize) -> CGFloat {
    guard scanAreaSize.width > 0 else { return 0 }
    return scanAreaSize.width * (portraitFrameInnerCornerRadius / portraitFrameAssetWidth)
  }
}

private final class ScanDimOverlayView: UIView {
  private weak var scanAreaView: UIView?
  private let maskLayer = CAShapeLayer()
  private let dimAlpha: CGFloat

  init(dimAlpha: CGFloat = ScanFrameLayout.dimAlpha) {
    self.dimAlpha = dimAlpha
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    isUserInteractionEnabled = false
    backgroundColor = UIColor.black.withAlphaComponent(dimAlpha)

    maskLayer.fillRule = .evenOdd
    maskLayer.fillColor = UIColor.white.cgColor
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func bindToScanAreaView(_ scanAreaView: UIView) {
    self.scanAreaView = scanAreaView
    updateForScanAreaLayout()
  }

  func updateForScanAreaLayout() {
    guard let scanAreaView,
          let superview,
          scanAreaView.superview == superview
    else {
      layer.mask = nil
      return
    }

    superview.layoutIfNeeded()

    guard !bounds.isEmpty else {
      layer.mask = nil
      return
    }

    var hole = convert(scanAreaView.bounds, from: scanAreaView)
    guard hole.width >= 1, hole.height >= 1 else {
      layer.mask = nil
      return
    }

    let holeOutset = ScanFrameLayout.scanFrameBorderWidth(for: scanAreaView.bounds.size)
    hole = hole.insetBy(dx: holeOutset, dy: holeOutset)

    let cornerRadius =
      ScanFrameLayout.scanFrameCornerRadius(for: scanAreaView.bounds.size) + holeOutset

    let path = UIBezierPath(rect: bounds)
    path.append(UIBezierPath(roundedRect: hole, cornerRadius: cornerRadius))

    maskLayer.frame = bounds
    maskLayer.path = path.cgPath
    layer.mask = maskLayer
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    updateForScanAreaLayout()
  }
}
