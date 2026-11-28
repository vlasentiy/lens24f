import 'card_scan_options.dart';
import 'card_scan_result.dart';
import 'scanned_card.dart';
import 'lens24f_platform_interface.dart';

export 'card_scan_options.dart';
export 'card_scan_result.dart';
export 'scanned_card.dart';

/// Flutter bindings for the Lens24 card scanner SDK.
class Lens24f {
  const Lens24f();

  /// Presents the card scanner and returns the result of the scan.
  ///
  /// Pass [options] to customize recognition behavior, UI strings, and styling.
  /// Use a `switch` on the returned [CardScanResult] to handle success,
  /// cancellation, manual input, and scan failures.
  ///
  /// Throws a [PlatformException] only for plugin setup errors
  /// (for example `no_activity` or `already_scanning`).
  Future<CardScanResult> scan({
    CardScanOptions options = const CardScanOptions(),
  }) {
    return Lens24fPlatform.instance.scan(options);
  }

  Future<String?> getPlatformVersion() {
    return Lens24fPlatform.instance.getPlatformVersion();
  }
}
