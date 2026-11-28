import 'package:flutter/services.dart';
import 'package:lens24f/lens24f.dart';
import 'package:lens24f_example/theme/demo_theme.dart';
import 'package:lens24f_example/util/scanned_card_format.dart';

/// What to show in the demo UI after [Lens24f.scan].
class ScanPresentation {
  const ScanPresentation({
    required this.headline,
    this.detail,
    this.cardImageBytes,
  });

  final String headline;
  final String? detail;
  final Uint8List? cardImageBytes;
}

// ---------------------------------------------------------------------------
// Optional helpers for this example app. Your app can inline the same logic.
// ---------------------------------------------------------------------------

/// `--dart-define=LENS24_LICENSE=…` or `null` for evaluation mode.
String? exampleLens24License() {
  const fromEnv = String.fromEnvironment('LENS24_LICENSE');
  return fromEnv.isEmpty ? null : fromEnv;
}

/// Scanner options for this example — tune flags and strings for your product.
CardScanOptions exampleCardScanOptions() {
  return CardScanOptions(
    scanExpirationDate: true,
    scanCardHolder: true,
    vibrationEnabled: true,
    saveCardImage: true,
    frameColor: demoAccentColor,
    localization: const CardScanLocalization(
      toolbarTitle: 'Scan card',
      scanHint: 'Align the card inside the frame',
      manualInputButtonText: 'Manual input',
      bottomHint: 'Scan the card or enter the card details manually',
    ),
  );
}

/// Handle every [CardScanResult] variant (recommended: `switch` in your UI layer).
ScanPresentation presentScanResult(CardScanResult result) {
  switch (result) {
    case CardScanSuccess(:final card):
      return ScanPresentation(
        headline: 'Card recognized',
        detail: formatScannedCard(card),
        cardImageBytes: decodeCardImageBase64(card.cardImageBase64),
      );
    case CardScanCancelled():
      return const ScanPresentation(
        headline: 'Scan cancelled',
        detail: 'You closed the scanner without saving a card.',
      );
    case CardScanManualInput():
      return const ScanPresentation(
        headline: 'Manual input',
        detail:
            'Open your own card form here — the SDK only signals that the user '
            'chose manual entry.',
      );
    case CardScanFailure(:final message):
      return ScanPresentation(
        headline: 'Scan blocked',
        detail: message,
      );
  }
}
