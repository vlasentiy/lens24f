/// Recognized card details from a successful scan.
class ScannedCard {
  const ScannedCard({
    required this.cardNumber,
    this.cardHolderName,
    this.expirationDate,
    this.cardImageBase64,
  });

  /// Recognized primary account number (PAN).
  final String cardNumber;

  /// Recognized cardholder name, when [CardScanOptions.scanCardHolder] is enabled.
  final String? cardHolderName;

  /// Recognized expiration date, when [CardScanOptions.scanExpirationDate] is enabled.
  final String? expirationDate;

  /// Base64-encoded JPEG of the aligned card image when
  /// [CardScanOptions.saveCardImage] is enabled.
  final String? cardImageBase64;

  factory ScannedCard.fromMap(Map<Object?, Object?> map) {
    return ScannedCard(
      cardNumber: map['cardNumber'] as String,
      cardHolderName: map['cardHolderName'] as String?,
      expirationDate: map['expirationDate'] as String?,
      cardImageBase64: map['cardImageBase64'] as String?,
    );
  }
}
