class CardDetails {
  final String cardNumber;
  final String expiryDate;
  final String? cardHolderName;
  final String cardType;
  final bool isValid;
  final bool isExpired;

  CardDetails({
    required this.cardNumber,
    required this.expiryDate,
    this.cardHolderName,
    this.cardType = 'Unknown',
    this.isValid = false,
    this.isExpired = false,
  });

  String get maskedCardNumber {
    if (cardNumber.length < 4) return cardNumber;
    final lastFour = cardNumber.substring(cardNumber.length - 4);
    return 'XXXX XXXX XXXX $lastFour';
  }

  @override
  String toString() {
    return 'CardDetails(cardNumber: $maskedCardNumber, expiry: $expiryDate, name: $cardHolderName, type: $cardType, valid: $isValid)';
  }
}
