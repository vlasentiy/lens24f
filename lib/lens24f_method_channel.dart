import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'lens24f_platform_interface.dart';
import 'scanned_card.dart';

/// An implementation of [Lens24fPlatform] that uses method channels.
class MethodChannelLens24f extends Lens24fPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('lens24f');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<ScannedCard> scanCard({
    bool scanExpirationDate = true,
    bool scanCardHolder = true,
    bool vibrationEnabled = true,
    bool saveCard = false,
    String? hint,
    String? toolbarTitle,
    String? manualInputButtonText,
    String? bottomHint,
    Color? frameColor,
  }) async {
    final map = await methodChannel.invokeMethod<Map<Object?, Object?>>(
      'scanCard',
      <String, Object?>{
        'scanExpirationDate': scanExpirationDate,
        'scanCardHolder': scanCardHolder,
        'vibrationEnabled': vibrationEnabled,
        'saveCard': saveCard,
        'hint': hint,
        'toolbarTitle': toolbarTitle,
        'manualInputButtonText': manualInputButtonText,
        'bottomHint': bottomHint,
        'frameColor': frameColor?.toARGB32(),
      },
    );
    if (map == null) {
      throw PlatformException(code: 'scan_failed', message: 'No card data returned.');
    }
    return ScannedCard.fromMap(map);
  }
}
