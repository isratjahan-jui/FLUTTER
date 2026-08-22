enum InvoiceStatus { ISSUED, PAID, CANCELLED }
enum InvoiceType { PROFORMA, FINAL }
enum TransactionType { CREDIT, DEBIT }

class Invoice {
  final int id;
  final String invoiceNumber;
  final double amount;
  final InvoiceStatus status;
  final InvoiceType type;
  final DateTime date;
  final int bookingId;
  final int customerId;
  final int hotelId;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.amount,
    required this.status,
    required this.type,
    required this.date,
    required this.bookingId,
    required this.customerId,
    required this.hotelId,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status']),
      type: _parseType(json['type']),
      date: DateTime.parse(json['invoiceDate']),
      bookingId: json['bookingId'],
      customerId: json['customerId'],
      hotelId: json['hotelId'],
    );
  }

  static InvoiceStatus _parseStatus(String? status) {
    switch (status) {
      case 'PAID': return InvoiceStatus.PAID;
      case 'CANCELLED': return InvoiceStatus.CANCELLED;
      case 'ISSUED':
      default: return InvoiceStatus.ISSUED;
    }
  }

  static InvoiceType _parseType(String? type) {
    return type == 'FINAL' ? InvoiceType.FINAL : InvoiceType.PROFORMA;
  }
}

class Receipt {
  final int id;
  final String receiptNumber;
  final double amount;
  final DateTime date;
  final int paymentId;
  final int customerId;

  Receipt({
    required this.id,
    required this.receiptNumber,
    required this.amount,
    required this.date,
    required this.paymentId,
    required this.customerId,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'],
      receiptNumber: json['receiptNumber'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['receiptDate']),
      paymentId: json['paymentId'],
      customerId: json['customerId'],
    );
  }
}

class Wallet {
  final int id;
  final double balance;
  final int userId;

  Wallet({required this.id, required this.balance, required this.userId});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'],
      balance: (json['balance'] ?? 0.0).toDouble(),
      userId: json['userId'],
    );
  }
}

class Transaction {
  final int id;
  final double amount;
  final TransactionType type;
  final String? note;
  final DateTime date;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.note,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      type: json['transactionType'] == 'DEBIT' ? TransactionType.DEBIT : TransactionType.CREDIT,
      note: json['note'],
      date: DateTime.parse(json['transactionDate']),
    );
  }
}

class Commission {
  final int id;
  final double amount;
  final double rate;
  final DateTime date;
  final int bookingId;

  Commission({
    required this.id,
    required this.amount,
    required this.rate,
    required this.date,
    required this.bookingId,
  });

  factory Commission.fromJson(Map<String, dynamic> json) {
    return Commission(
      id: json['id'],
      amount: (json['amount'] ?? 0.0).toDouble(),
      rate: (json['commissionRate'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['commissionDate']),
      bookingId: json['bookingId'],
    );
  }
}
