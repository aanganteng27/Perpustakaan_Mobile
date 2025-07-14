import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/borrow_history.dart';
import 'book_detail_screen.dart';

class BookListScreen extends StatelessWidget {
  final List<Book> books;
  final List<BorrowHistory> borrowHistory;
  final bool isLoading;
  final Function(Book) onBorrow;
  final String userId;

  const BookListScreen({
    Key? key,
    required this.books,
    required this.borrowHistory,
    required this.isLoading,
    required this.onBorrow,
    required this.userId,
  }) : super(key: key);

  bool _isBookBorrowed(Book book) {
    return borrowHistory.any(
      (history) =>
          history.book.id == book.id &&
          history.returnDate == null &&
          !history.isLost,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3F4F6), Color(0xFFE3F2FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  final isBorrowed = _isBookBorrowed(book);

                  return Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(book: book),
                          ),
                        );
                      },
                      child: _buildBookCard(context, book, isBorrowed),
                    ),
                  );
                },
              ),
    );
  }

  Widget _buildBookCard(BuildContext context, Book book, bool isBorrowed) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child:
                  book.imageUrl.isNotEmpty
                      ? Image.network(
                        book.imageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Container(
                              height: 200,
                              color: Colors.grey[300],
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image, size: 60),
                            ),
                      )
                      : Container(
                        height: 200,
                        color: Colors.grey[300],
                        alignment: Alignment.center,
                        child: const Icon(Icons.image, size: 60),
                      ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Penulis: ${book.author}',
                    style: const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    book.description.isNotEmpty
                        ? book.description
                        : 'Tidak ada deskripsi.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _actionButton(
                      label: isBorrowed ? '📚 Dipinjam' : 'Pinjam Sekarang',
                      bgColor:
                          isBorrowed ? Colors.grey.shade300 : Colors.indigo,
                      textColor: isBorrowed ? Colors.black45 : Colors.white,
                      onPressed: isBorrowed ? null : () => onBorrow(book),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color bgColor,
    required Color textColor,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
