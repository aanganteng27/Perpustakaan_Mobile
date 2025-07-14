class Loan {
  final String id;
  final String bookId;
  final DateTime loanDate;
  final DateTime? returnDate;
  final bool isReturned;

  Loan({
    required this.id,
    required this.bookId,
    required this.loanDate,
    this.returnDate,
    this.isReturned = false,
  });

  // Factory constructor untuk parsing JSON dari API
  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'].toString(),
      bookId: json['book_id'].toString(),
      loanDate: DateTime.parse(json['loan_date']),
      returnDate:
          json['return_date'] != null
              ? DateTime.parse(json['return_date'])
              : null,
      isReturned: json['is_returned'] ?? false,
    );
  }

  // Method untuk konversi ke JSON, misal untuk update atau kirim ke API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'loan_date': loanDate.toIso8601String(),
      'return_date': returnDate?.toIso8601String(),
      'is_returned': isReturned,
    };
  }
}
