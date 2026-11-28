import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'card_scan_options.dart';
import 'card_scan_result.dart';
import 'scanned_card.dart';
import 'lens24f_platform_interface.dart';

/// An implementation of [Lens24fPlatform] that uses method channels.
class MethodChannelLens24f extends Lens24fPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('lens24f');

  @override
  Future<void> init({String? license}) async {
    await methodChannel.invokeMethod<void>('initLicense', <String, Object?>{
      'license': license,
    });
  }

  @override
  Future<CardScanResult> scan(CardScanOptions options) async {
    try {
      final map = await methodChannel.invokeMethod<Map<Object?, Object?>>(
        'scanCard',
        options.toMap(),
      );
      if (map == null) {
        return const CardScanFailure('No card data returned.');
      }
      return CardScanSuccess(ScannedCard.fromMap(map));
    } on PlatformException catch (error) {
      switch (error.code) {
        case 'cancelled':
          return const CardScanCancelled();
        case 'manual_input':
          return const CardScanManualInput();
        case 'scan_failed':
          return CardScanFailure(
            error.message ?? 'Card scan failed.',
            code: error.code,
          );
        case 'license_required':
          return CardScanFailure(
            error.message ?? 'A valid Lens24 license is required.',
            code: error.code,
          );
        case 'camera_permission_denied':
          return CardScanFailure(
            error.message ?? 'Camera permission denied.',
            code: error.code,
          );
        default:
          rethrow;
      }
    }
  }
}
