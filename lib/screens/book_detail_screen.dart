import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/book.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;

  const BookDetailScreen({Key? key, required this.book}) : super(key: key);

  void _openEbook(BuildContext context) async {
    if (book.ebookUrl.isEmpty) {
      _showCustomSnackBar(
        context,
        'Wah, eBook belum tersedia untuk buku ini.',
        Icons.warning_amber_rounded,
      );
      return;
    }

    final Uri url = Uri.parse(book.ebookUrl);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      _showCustomSnackBar(
        context,
        'Gagal membuka link eBook.',
        Icons.error_outline,
      );
    }
  }

  void _showCustomSnackBar(
    BuildContext context,
    String message,
    IconData icon,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: GoogleFonts.plusJakartaSans()),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // APPBAR MODERN DENGAN EFEK BLUR
          SliverAppBar(
            expandedHeight: 400.0,
            floating: false,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF1E3A8A),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black26,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Image Background dengan Overlay Glow
                  Hero(
                    tag: 'book-${book.id}',
                    child: Image.network(
                      book.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => Container(color: Colors.blueGrey),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                  // Info Singkat di Atas Gambar
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            book.category.toUpperCase(), // UPDATE: Ambil dari backend
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          book.title,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              const Shadow(
                                color: Colors.black45,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ISI DETAIL BUKU
          SliverToBoxAdapter(
            child: Container(
              transform: Matrix4.translationValues(0, -20, 0),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row Info (Stock, Year, Category)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(Icons.inventory_2_rounded, book.stock.toString(), "Stok"), // UPDATE: Stok real
                        _buildStatItem(
                          Icons.calendar_month_rounded,
                          book.year, // UPDATE: Tahun real
                          "Tahun",
                        ),
                        _buildStatItem(Icons.style_rounded, book.category, "Kategori"), // UPDATE: Kategori real
                      ],
                    ),
                    const SizedBox(height: 35),

                    Text(
                      "Tentang Buku",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1E2D),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Card Deskripsi dengan Glassmorphism style
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(color: Colors.blue.shade50),
                      ),
                      child: Text(
                        book.description.isNotEmpty
                            ? book.description
                            : 'Deskripsi belum tersedia untuk buku ini.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          color: Colors.blueGrey.shade700,
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      "Detail Informasi",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1E2D),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildDetailRow("Penulis", book.author),
                    _buildDetailRow("ISBN", book.isbn), // UPDATE: ISBN real
                    _buildDetailRow("Kategori", book.category), // UPDATE: Kategori real

                    const SizedBox(height: 120), // Spacer untuk tombol bawah
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // FLOATING ACTION BUTTON - TOMBOL PINJAM & BACA
      bottomSheet: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Row(
              children: [
                // Tombol Baca (Kiri)
                if (book.ebookUrl.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(right: 15),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.chrome_reader_mode_outlined,
                        color: Color(0xFF1E3A8A),
                      ),
                      onPressed: () => _openEbook(context),
                    ),
                  ),

                // Tombol Pinjam (Utama)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: book.stock > 0 
                              ? const Color(0xFF3B82F6).withOpacity(0.4)
                              : Colors.transparent,
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      gradient: LinearGradient(
                        colors: book.stock > 0 
                            ? [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)]
                            : [Colors.grey, Colors.grey.shade400],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: book.stock > 0 ? () {
                        _showCustomSnackBar(
                          context,
                          "Permintaan pinjaman dikirim!",
                          Icons.check_circle_outline,
                        );
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        book.stock > 0 ? 'Pinjam Buku Sekarang' : 'Stok Habis',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF3B82F6), size: 28), // Konsisten ke biru agar pro
        const SizedBox(height: 5),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E3A8A),
            ),
          ),
        ],
      ),
    );
  }
}