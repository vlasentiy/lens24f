import 'dart:convert';
import 'dart:typed_data';

import 'package:lens24f/lens24f.dart';

/// Groups PAN digits as `#### #### #### ####`.
String formatCardNumber(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return raw;
  final parts = <String>[];
  for (var i = 0; i < digits.length; i += 4) {
    final end = i + 4;
    parts.add(digits.substring(i, end > digits.length ? digits.length : end));
  }
  return parts.join(' ');
}

String formatScannedCard(ScannedCard card) {
  final lines = <String>[formatCardNumber(card.cardNumber)];
  if (card.cardHolderName != null && card.cardHolderName!.isNotEmpty) {
    lines.add(card.cardHolderName!);
  }
  if (card.expirationDate != null && card.expirationDate!.isNotEmpty) {
    lines.add('Expires ${card.expirationDate}');
  }
  return lines.join('\n');
}

Uint8List? decodeCardImageBase64(String? cardImageBase64) {
  if (cardImageBase64 == null || cardImageBase64.isEmpty) {
    return null;
  }
  try {
    return base64Decode(cardImageBase64);
  } on FormatException {
    return null;
  }
}
