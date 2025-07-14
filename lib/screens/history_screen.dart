import 'package:flutter/material.dart';
import '../models/borrow_history.dart';
import '../services/loan_service.dart';

class HistoryScreen extends StatefulWidget {
  final String userId;

  const HistoryScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<BorrowHistory> borrowHistories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBorrowHistory();
  }

  Future<void> fetchBorrowHistory() async {
    try {
      final histories = await LoanService.fetchBorrowHistory(widget.userId);
      setState(() {
        borrowHistories = histories;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching borrow history: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        backgroundColor: Colors.brown,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : borrowHistories.isEmpty
              ? const Center(child: Text('Belum ada riwayat peminjaman.'))
              : ListView.builder(
                itemCount: borrowHistories.length,
                itemBuilder: (context, index) {
                  final history = borrowHistories[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(history.book.title),
                      subtitle: Text(
                        'Dipinjam: ${_formatDate(history.borrowDate)}'
                        '${history.returnDate != null ? '\nDikembalikan: ${_formatDate(history.returnDate!)}' : ''}',
                      ),
                      trailing:
                          history.returnDate != null
                              ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                              : const Icon(
                                Icons.access_time,
                                color: Colors.orange,
                              ),
                    ),
                  );
                },
              ),
    );
  }
}
