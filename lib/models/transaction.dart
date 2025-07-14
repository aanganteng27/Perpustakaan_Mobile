class Transaction {
  final String id;
  final String userId;
  final String bookId;
  final DateTime borrowDate;
  final DateTime? returnDate;

  Transaction({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.borrowDate,
    this.returnDate,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'],
    userId: json['userId'],
    bookId: json['bookId'],
    borrowDate: DateTime.parse(json['borrowDate']),
    returnDate: json['returnDate'] != null
        ? DateTime.parse(json['returnDate'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'bookId': bookId,
    'borrowDate': borrowDate.toIso8601String(),
    'returnDate': returnDate?.toIso8601String(),
  };
}
