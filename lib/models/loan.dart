import 'package:perpustakaan_app/models/book.dart'; // Sesuaikan dengan path model Book kamu

class Loan {
  final String id;
  final String bookId;
  final DateTime? borrowedAt; // Jadi nullable karena saat pending ini null
  final DateTime? dueDate;    // Jadi nullable karena saat pending ini null
  final DateTime? returnedAt;
  final String status;        // Pengganti isReturned, sesuai Enum di DB
  final Book? book;           // Menampung data buku jika di-load dari API

  Loan({
    required this.id,
    required this.bookId,
    this.borrowedAt,
    this.dueDate,
    this.returnedAt,
    required this.status,
    this.book,
  });

  // Factory constructor untuk parsing JSON dari API
  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'].toString(),
      bookId: json['book_id'].toString(),
      // Gunakan pemeriksaan null karena saat 'pending', tanggal-tanggal ini kosong dari backend
      borrowedAt: json['borrowed_at'] != null 
          ? DateTime.parse(json['borrowed_at']) 
          : null,
      dueDate: json['due_date'] != null 
          ? DateTime.parse(json['due_date']) 
          : null,
      returnedAt: json['returned_at'] != null 
          ? DateTime.parse(json['returned_at']) 
          : null,
      status: json['status'] ?? 'pending',
      // Pastikan backend mengirim relasi 'book' lewat eager loading
      book: json['book'] != null ? Book.fromJson(json['book']) : null,
    );
  }

  // Method untuk konversi ke JSON (jika diperlukan untuk pengiriman data balik)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'borrowed_at': borrowedAt?.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'returned_at': returnedAt?.toIso8601String(),
      'status': status,
    };
  }
}