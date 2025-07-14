import 'package:flutter/material.dart';
import '../models/borrow_history.dart';
import '../services/loan_service.dart';

class BorrowScreen extends StatefulWidget {
  final String userId;

  const BorrowScreen({super.key, required this.userId});

  @override
  State<BorrowScreen> createState() => _BorrowScreenState();
}

class _BorrowScreenState extends State<BorrowScreen> {
  late Future<List<BorrowHistory>> _borrowHistoryFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _borrowHistoryFuture = LoanService.fetchUserLoans(widget.userId);
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _loadHistory();
    });
  }

  void _handleReportLost(BorrowHistory history) async {
    try {
      await LoanService.reportLost(history.id ?? '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Buku dilaporkan hilang.')));
      _refreshHistory();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal melapor kehilangan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Abu muda elegan
      body: FutureBuilder<List<BorrowHistory>>(
        future: _borrowHistoryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.blue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi kesalahan: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada buku yang dipinjam.',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            );
          }

          final borrowedBooks =
              snapshot.data!
                  .where(
                    (history) =>
                        history.returnDate == null && history.isLost != true,
                  )
                  .toList();

          if (borrowedBooks.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada buku yang sedang dipinjam.',
                style: TextStyle(color: Colors.black54),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshHistory,
            color: Colors.white,
            backgroundColor: Colors.blue,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              itemCount: borrowedBooks.length,
              itemBuilder: (context, index) {
                final history = borrowedBooks[index];
                final book = history.book;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),
                        child:
                            book.imageUrl.isNotEmpty
                                ? Image.network(
                                  book.imageUrl,
                                  width: 80,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Container(
                                        width: 80,
                                        height: 110,
                                        color: Colors.grey.shade300,
                                        child: const Icon(
                                          Icons.book,
                                          size: 40,
                                          color: Colors.grey,
                                        ),
                                      ),
                                )
                                : Container(
                                  width: 80,
                                  height: 110,
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.book,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Penulis: ${book.author}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () => _handleReportLost(history),
                                  icon: const Icon(Icons.report_gmailerrorred),
                                  label: const Text('Lapor Hilang'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
