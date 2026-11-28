import 'package:flutter/foundation.dart';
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

/// In-app and copy-paste init pattern (`--dart-define=LENS24_LICENSE=…`).
const exampleInitLicenseSnippet = '''String? exampleLens24License() {
  const fromEnv = String.fromEnvironment('LENS24_LICENSE');
  return fromEnv.isEmpty ? null : fromEnv;
}

await Lens24f.init(license: exampleLens24License());''';

/// Recommended scan + result handling (includes [CardScanFailure.code]).
const exampleScanSnippet = '''final result = await const Lens24f().scan(
  options: exampleCardScanOptions(),
);

switch (result) {
  case CardScanSuccess(:final card):
    break;
  case CardScanCancelled():
    break;
  case CardScanManualInput():
    break;
  case CardScanFailure(:final message, :final code):
    if (code == 'license_required') {
      // Trial ended or no valid license.
    } else if (code == 'camera_permission_denied') {
      // Open Settings and enable camera for this app.
    } else if (code == 'scan_failed') {
      // Other camera or SDK error.
    }
    break;
}''';

/// `--dart-define=LENS24_LICENSE=…` or `null` for evaluation mode.
String? exampleLens24License() {
  const fromEnv = String.fromEnvironment('LENS24_LICENSE');
  return fromEnv.isEmpty ? null : fromEnv;
}

String? _cachedDevLicenseAsset;

/// Prefer compile-time [exampleLens24License]; else first line of `assets/license.local.txt`.
Future<String?> resolveExampleLens24License() async {
  final fromDefine = exampleLens24License();
  if (fromDefine != null) {
    return fromDefine;
  }
  if (_cachedDevLicenseAsset != null) {
    return _cachedDevLicenseAsset;
  }
  try {
    final raw = await rootBundle.loadString('assets/license.local.txt');
    final line = raw
        .split('\n')
        .map((s) => s.trim())
        .firstWhere(
          (s) => s.isNotEmpty && !s.startsWith('#'),
          orElse: () => '',
        );
    if (line.isEmpty) {
      return null;
    }
    _cachedDevLicenseAsset = line;
    if (kDebugMode) {
      debugPrint('lens24f_example: loaded license from assets/license.local.txt');
    }
    return line;
  } on FlutterError {
    return null;
  }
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
            'chose manual entry. (Native cancel wording does not apply to this '
            'result type.)',
      );
    case CardScanFailure(:final message, :final code):
      final headline = switch (code) {
        'license_required' => 'License required',
        'camera_permission_denied' => 'Camera access required',
        'scan_failed' => 'Scan failed',
        _ => 'Scan blocked',
      };
      final detail = switch (code) {
        'license_required' =>
          '$message\n\nRenew or purchase a commercial license for production.',
        'camera_permission_denied' =>
          '$message\n\nEnable camera access for this app in system Settings, then try again.',
        'scan_failed' => message,
        _ => message,
      };
      return ScanPresentation(headline: headline, detail: detail);
  }
}
