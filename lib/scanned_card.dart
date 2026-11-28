class ScannedCard {
  const ScannedCard({
    required this.cardNumber,
    this.cardHolderName,
    this.expirationDate,
    this.cardImageBase64,
  });

  final String cardNumber;
  final String? cardHolderName;
  final String? expirationDate;

  /// Base64-encoded JPEG of the aligned card image when [saveCard] is enabled.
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
