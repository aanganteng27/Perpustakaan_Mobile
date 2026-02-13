import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/book.dart';
import '../models/loan.dart'; // Diupdate menggunakan model Loan terbaru
import 'book_detail_screen.dart';

class BookListScreen extends StatelessWidget {
  final List<Book> books;
  final List<Loan> borrowHistory; // Diupdate menjadi List<Loan>
  final bool isLoading;
  final Function(Book) onBorrow;

  const BookListScreen({
    Key? key,
    required this.books,
    required this.borrowHistory,
    required this.isLoading,
    required this.onBorrow,
  }) : super(key: key);

  bool _isBookBorrowed(Book book) {
    // Menyesuaikan pengecekan dengan property yang ada di model Loan
    return borrowHistory.any(
      (history) =>
          history.book?.id == book.id &&
          (history.status == 'dipinjam' || history.status == 'pending'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFF),
      child:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
                ),
              )
              : ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  final isBorrowed = _isBookBorrowed(book);

                  return _LuxuryBookCard(
                    book: book,
                    isBorrowed: isBorrowed,
                    onBorrow: onBorrow,
                  );
                },
              ),
    );
  }
}

class _LuxuryBookCard extends StatefulWidget {
  final Book book;
  final bool isBorrowed;
  final Function(Book) onBorrow;

  const _LuxuryBookCard({
    required this.book,
    required this.isBorrowed,
    required this.onBorrow,
  });

  @override
  State<_LuxuryBookCard> createState() => _LuxuryBookCardState();
}

class _LuxuryBookCardState extends State<_LuxuryBookCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final int currentStock = widget.book.stock;
    final bool isOutOfStock = currentStock <= 0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailScreen(book: widget.book),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 25),
        transform:
            _isPressed ? (Matrix4.identity()..scale(0.97)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF1A237E,
              ).withOpacity(_isPressed ? 0.05 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Gambar dengan Badge Stok
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  child: Hero(
                    tag: 'book-img-${widget.book.id}',
                    child:
                        widget.book.imageUrl.isNotEmpty
                            ? Image.network(
                              widget.book.imageUrl,
                              height: 230,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) => Container(
                                    height: 230,
                                    color: Colors.grey[100],
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  ),
                            )
                            : Container(
                              height: 230,
                              color: Colors.grey[100],
                              child: const Icon(
                                Icons.image,
                                size: 50,
                                color: Colors.grey,
                              ),
                            ),
                  ),
                ),
                Positioned(
                  top: 15,
                  left: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        const BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color:
                              isOutOfStock
                                  ? Colors.red
                                  : Colors.greenAccent.shade700,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isOutOfStock
                              ? 'STOK HABIS'
                              : 'TERSEDIA: $currentStock',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color:
                                isOutOfStock
                                    ? Colors.red
                                    : Colors.green.shade800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Detail Buku
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.book.title,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A237E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.bookmark_border,
                        color: Color(0xFF1A237E),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Karya ${widget.book.author}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.blueGrey.shade400,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    widget.book.description.isNotEmpty
                        ? widget.book.description
                        : 'Jelajahi ilmu pengetahuan dan petualangan baru melalui buku pilihan ini.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Aksi Tombol: Detail & Pinjam
                  Row(
                    children: [
                      // Tombol Detail
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => BookDetailScreen(book: widget.book),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            side: const BorderSide(
                              color: Color(0xFF1A237E),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            'DETAIL',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: const Color(0xFF1A237E),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tombol Pinjam (Luxury Button)
                      Expanded(
                        flex: 2,
                        child: _buildLuxuryButton(
                          label:
                              widget.isBorrowed
                                  ? 'DIPINJAM'
                                  : isOutOfStock
                                  ? 'HABIS'
                                  : 'PINJAM SEKARANG',
                          icon:
                              widget.isBorrowed
                                  ? Icons.history
                                  : Icons.local_library_rounded,
                          isDisabled: widget.isBorrowed || isOutOfStock,
                          onPressed: () => widget.onBorrow(widget.book),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLuxuryButton({
    required String label,
    required IconData icon,
    required bool isDisabled,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: isDisabled ? null : onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.2,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isDisabled ? Colors.grey.shade200 : const Color(0xFF1A237E),
        foregroundColor: isDisabled ? Colors.black38 : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        elevation: isDisabled ? 0 : 5,
        shadowColor: const Color(0xFF1A237E).withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
