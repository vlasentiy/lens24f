import 'scanned_card.dart';

/// Result of presenting the card scanner.
sealed class CardScanResult {
  const CardScanResult();
}

/// A card was scanned successfully.
final class CardScanSuccess extends CardScanResult {
  const CardScanSuccess(this.card);

  final ScannedCard card;
}

/// The user dismissed the scanner without scanning.
final class CardScanCancelled extends CardScanResult {
  const CardScanCancelled();
}

/// The user chose manual card entry instead of scanning.
final class CardScanManualInput extends CardScanResult {
  const CardScanManualInput();
}

/// Scanning failed before a card could be recognized.
///
/// Returned when native code reports `scan_failed`, `license_required`, or
/// `camera_permission_denied` (for example evaluation ended, camera error, or
/// missing card data). Check [code] to distinguish failure kinds.
final class CardScanFailure extends CardScanResult {
  const CardScanFailure(this.message, {this.code});

  /// Human-readable detail from the native layer.
  final String message;

  /// Native error code when available, e.g. `license_required`, `scan_failed`,
  /// or `camera_permission_denied`.
  final String? code;
}
