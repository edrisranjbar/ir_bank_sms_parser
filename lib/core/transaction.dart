/// Represents a unified transaction model extracted from Iranian bank SMS messages.
class Transaction {
  /// The transaction amount in Rials.
  final int amount;

  /// The type of transaction (e.g., "خرید", "برداشت", "واریز", "پرداخت").
  final String type;

  /// The masked card number (e.g., "1234****5678").
  final String? cardMask;

  /// The account balance after the transaction in Rials.
  final int? balance;

  /// The transaction reference number or tracking code.
  final String? reference;

  /// The transaction date and time.
  final DateTime? date;

  /// The direction of the transaction: 'in' for incoming, 'out' for outgoing.
  final TransactionDirection direction;

  /// The name of the bank that sent the SMS.
  final String bankName;

  /// Additional raw data from the SMS that might be useful.
  final Map<String, dynamic>? metadata;

  const Transaction({
    required this.amount,
    required this.type,
    this.cardMask,
    this.balance,
    this.reference,
    this.date,
    required this.direction,
    required this.bankName,
    this.metadata,
  });

  /// Creates a copy of this transaction with the given fields replaced.
  Transaction copyWith({
    int? amount,
    String? type,
    String? cardMask,
    int? balance,
    String? reference,
    DateTime? date,
    TransactionDirection? direction,
    String? bankName,
    Map<String, dynamic>? metadata,
  }) {
    return Transaction(
      amount: amount ?? this.amount,
      type: type ?? this.type,
      cardMask: cardMask ?? this.cardMask,
      balance: balance ?? this.balance,
      reference: reference ?? this.reference,
      date: date ?? this.date,
      direction: direction ?? this.direction,
      bankName: bankName ?? this.bankName,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'Transaction('
        'amount: $amount, '
        'type: $type, '
        'cardMask: $cardMask, '
        'balance: $balance, '
        'reference: $reference, '
        'date: $date, '
        'direction: $direction, '
        'bankName: $bankName'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction &&
        other.amount == amount &&
        other.type == type &&
        other.cardMask == cardMask &&
        other.balance == balance &&
        other.reference == reference &&
        other.date == date &&
        other.direction == direction &&
        other.bankName == bankName;
  }

  @override
  int get hashCode {
    return Object.hash(
      amount,
      type,
      cardMask,
      balance,
      reference,
      date,
      direction,
      bankName,
    );
  }
}

/// Represents the direction of a transaction.
enum TransactionDirection {
  /// Incoming transaction (deposit, transfer in, etc.)
  in_,

  /// Outgoing transaction (withdrawal, purchase, payment, etc.)
  out,
}
