import 'package:flutter/painting.dart';

import 'lens24f_platform_interface.dart';
import 'scanned_card.dart';

export 'scanned_card.dart';

class Lens24f {
  Future<String?> getPlatformVersion() {
    return Lens24fPlatform.instance.getPlatformVersion();
  }

  /// Opens the card scanner.
  ///
  /// [frameColor] tints the scanning frame (and related chrome on Android).
  /// When null, each platform uses its SDK default (typically `#8DC641`).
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
  }) {
    return Lens24fPlatform.instance.scanCard(
      scanExpirationDate: scanExpirationDate,
      scanCardHolder: scanCardHolder,
      vibrationEnabled: vibrationEnabled,
      saveCard: saveCard,
      hint: hint,
      toolbarTitle: toolbarTitle,
      manualInputButtonText: manualInputButtonText,
      bottomHint: bottomHint,
      frameColor: frameColor,
    );
  }
}
