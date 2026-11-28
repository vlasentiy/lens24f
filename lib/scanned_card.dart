/// Recognized card details from a successful scan.
///
/// Treat [cardNumber], [cardHolderName], [expirationDate], and [cardImageBase64]
/// as sensitive cardholder data: do not log them, avoid persisting them, and
/// mask the PAN in user-visible UI (for example show only the last four digits).
class ScannedCard {
  const ScannedCard({
    required this.cardNumber,
    this.cardHolderName,
    this.expirationDate,
    this.cardImageBase64,
  });

  /// Recognized primary account number (PAN). Do not log or store longer than needed.
  final String cardNumber;

  /// Recognized cardholder name, when [CardScanOptions.scanCardHolder] is enabled.
  final String? cardHolderName;

  /// Recognized expiration date, when [CardScanOptions.scanExpirationDate] is enabled.
  final String? expirationDate;

  /// Base64-encoded JPEG card preview when [CardScanOptions.saveCardImage] is enabled.
  ///
  /// The image may show readable PAN and name; decode only when needed and discard
  /// the bytes after use.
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
