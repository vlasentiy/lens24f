import 'card_scan_options.dart';
import 'card_scan_result.dart';
import 'lens24f_platform_interface.dart';

export 'card_scan_options.dart';
export 'card_scan_result.dart';
export 'scanned_card.dart';

/// Flutter bindings for the Lens24 card scanner SDK.
class Lens24f {
  const Lens24f();

  /// Registers a purchased license string with the native plugin.
  ///
  /// Call once before [scan], typically during app startup. Omit [license] or
  /// pass `null` for evaluation mode (time-limited trial and watermark are
  /// enforced natively on iOS and Android).
  ///
  /// Throws [PlatformException](https://api.flutter.dev/flutter/services/PlatformException-class.html)
  /// with code `invalid_license` when the key is
  /// malformed, expired, or not valid for this app's bundle id / applicationId.
  static Future<void> init({String? license}) {
    return Lens24fPlatform.instance.init(license: license);
  }

  /// Presents the card scanner and returns the result of the scan.
  ///
  /// If [Lens24f.init] was never called, evaluation mode applies (trial and
  /// watermark). Call [init] with a production license before shipping.
  ///
  /// Pass [options] to customize recognition behavior, UI strings, and styling.
  /// Use a `switch` on the returned [CardScanResult] to handle success,
  /// cancellation, manual input, and scan failures.
  ///
  /// Throws a [PlatformException](https://api.flutter.dev/flutter/services/PlatformException-class.html)
  /// only for plugin setup errors
  /// (for example `no_activity` or `already_scanning`).
  Future<CardScanResult> scan({
    CardScanOptions options = const CardScanOptions(),
  }) {
    return Lens24fPlatform.instance.scan(options);
  }
}
