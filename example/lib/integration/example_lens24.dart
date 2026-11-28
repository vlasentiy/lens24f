import 'package:flutter/services.dart';
import 'package:lens24f/lens24f.dart';
import 'package:lens24f_example/theme/demo_theme.dart';
import 'package:lens24f_example/util/scanned_card_format.dart';

/// Result of calling [bootstrapLens24] at startup.
class Lens24Bootstrap {
  const Lens24Bootstrap({
    required this.usingLicenseKey,
    this.initError,
    this.nativePluginVersion,
  });

  final bool usingLicenseKey;
  final String? initError;
  final String? nativePluginVersion;

  bool get isReady => initError == null;
}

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
// Copy these patterns into your app — this file is the integration reference.
// ---------------------------------------------------------------------------

/// Call once before [Lens24f.scan], e.g. from `initState` or app bootstrap.
///
/// Licensed builds: pass your key with
/// `--dart-define=LENS24_LICENSE=your_key` and read it via [String.fromEnvironment].
Future<Lens24Bootstrap> bootstrapLens24(Lens24f lens24f) async {
  const licenseFromEnv = String.fromEnvironment('LENS24_LICENSE');
  final license = licenseFromEnv.isEmpty ? null : licenseFromEnv;

  try {
    await Lens24f.init(license: license);
    final version = await lens24f.getPlatformVersion();
    return Lens24Bootstrap(
      usingLicenseKey: license != null,
      nativePluginVersion: version,
    );
  } on PlatformException catch (e) {
    return Lens24Bootstrap(
      usingLicenseKey: license != null,
      initError: e.message ?? e.code,
    );
  } catch (e) {
    return Lens24Bootstrap(
      usingLicenseKey: license != null,
      initError: e.toString(),
    );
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
            'chose manual entry.',
      );
    case CardScanFailure(:final message):
      return ScanPresentation(
        headline: 'Scan blocked',
        detail: message,
      );
  }
}
