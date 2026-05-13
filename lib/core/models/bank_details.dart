class BankDetails {
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String? bankName;

  BankDetails({
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    this.bankName,
  });

  String get maskedAccountNumber {
    if (accountNumber.length < 4) return accountNumber;
    final lastFour = accountNumber.substring(accountNumber.length - 4);
    final masking = '*' * (accountNumber.length - 4);
    // Usually bank accounts are long, so maybe just show last 4
    return '${masking.substring(0, masking.length.clamp(0, 8))} $lastFour';
  }

  @override
  String toString() {
    return 'BankDetails(name: $accountHolderName, account: $accountNumber, ifsc: $ifscCode)';
  }
}
