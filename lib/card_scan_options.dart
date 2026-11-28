import 'package:flutter/painting.dart';

/// Localized strings shown in the card scanner UI.
class CardScanLocalization {
  const CardScanLocalization({
    this.scanHint,
    this.toolbarTitle,
    this.manualInputButtonText,
    this.bottomHint,
  });

  /// Hint shown near the scanning frame.
  final String? scanHint;

  /// Title displayed in the scanner toolbar.
  final String? toolbarTitle;

  /// Label for the manual card entry button.
  final String? manualInputButtonText;

  /// Hint shown below the scanning frame.
  final String? bottomHint;
}

/// Configuration for a card scan session.
class CardScanOptions {
  const CardScanOptions({
    this.scanExpirationDate = true,
    this.scanCardHolder = true,
    this.vibrationEnabled = true,
    this.saveCardImage = false,
    this.localization = const CardScanLocalization(),
    this.frameColor,
  });

  /// Whether to recognize the card expiration date.
  final bool scanExpirationDate;

  /// Whether to recognize the cardholder name.
  final bool scanCardHolder;

  /// Whether to vibrate when a card is detected.
  final bool vibrationEnabled;

  /// Whether to capture and return a JPEG image of the scanned card.
  final bool saveCardImage;

  /// UI strings shown in the scanner.
  final CardScanLocalization localization;

  /// Tint color for the scanning frame and related chrome.
  ///
  /// When null, each platform uses its SDK default (typically `#8DC641`).
  final Color? frameColor;

  Map<String, Object?> toMap() => <String, Object?>{
        'scanExpirationDate': scanExpirationDate,
        'scanCardHolder': scanCardHolder,
        'vibrationEnabled': vibrationEnabled,
        'saveCard': saveCardImage,
        'hint': localization.scanHint,
        'toolbarTitle': localization.toolbarTitle,
        'manualInputButtonText': localization.manualInputButtonText,
        'bottomHint': localization.bottomHint,
        'frameColor': frameColor?.toARGB32(),
      };
}
