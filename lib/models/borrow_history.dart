import 'book.dart';

class BorrowHistory {
  final String? id;
  final Book book;
  final DateTime borrowDate;
  final DateTime? returnDate;
  final bool isLost;

  BorrowHistory({
    this.id,
    required this.book,
    required this.borrowDate,
    this.returnDate,
    this.isLost = false,
  });

  factory BorrowHistory.empty() {
    return BorrowHistory(
      id: null,
      book: Book.empty(),
      borrowDate: DateTime.fromMillisecondsSinceEpoch(0),
      returnDate: null,
      isLost: false,
    );
  }

  factory BorrowHistory.fromJson(Map<String, dynamic> json) {
    return BorrowHistory(
      id: json['id']?.toString(),
      book: json['book'] != null ? Book.fromJson(json['book']) : Book.empty(),
      borrowDate:
          DateTime.tryParse(json['borrowed_at'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      returnDate:
          json['returned_at'] != null
              ? DateTime.tryParse(json['returned_at'])
              : null,
      isLost: json['is_lost'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book': book.toJson(),
      'borrowed_at': borrowDate.toIso8601String(),
      'returned_at': returnDate?.toIso8601String(),
      'is_lost': isLost,
    };
  }
}
