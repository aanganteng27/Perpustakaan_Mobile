import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/loan.dart'; // Pastikan path ini benar
import '../services/loan_service.dart';
import '../providers/auth_provider.dart';

class BorrowScreen extends StatefulWidget {
  const BorrowScreen({super.key});

  @override
  State<BorrowScreen> createState() => _BorrowScreenState();
}

class _BorrowScreenState extends State<BorrowScreen> {
  late Future<List<Loan>> _borrowHistoryFuture;
  late String _userId;

  @override
  void initState() {
    super.initState();
    _userId = Provider.of<AuthProvider>(context, listen: false).userId;
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _borrowHistoryFuture = LoanService.fetchUserLoans(_userId);
    });
  }

  Future<void> _refreshHistory() async {
    _loadHistory();
  }

  void _handleReportLost(Loan history) async {
    try {
      await LoanService.reportLost(history.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Buku berhasil dilaporkan hilang',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadHistory();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal melapor: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: RefreshIndicator(
        onRefresh: _refreshHistory,
        color: const Color(0xFF1A237E),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            FutureBuilder<List<Loan>>(
              future: _borrowHistoryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1A237E),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'Gagal memuat data: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }

                final allLoans = snapshot.data ?? [];

                if (allLoans.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada aktivitas peminjaman',
                            style: GoogleFonts.poppins(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final loan = allLoans[index];
                      return FadeInUp(
                        duration: Duration(milliseconds: 400 + (index * 100)),
                        child: _LuxuryBorrowCard(
                          loan: loan,
                          onReport: () => _handleReportLost(loan),
                        ),
                      );
                    }, childCount: allLoans.length),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LuxuryBorrowCard extends StatefulWidget {
  final Loan loan;
  final VoidCallback onReport;

  const _LuxuryBorrowCard({required this.loan, required this.onReport});

  @override
  State<_LuxuryBorrowCard> createState() => _LuxuryBorrowCardState();
}

class _LuxuryBorrowCardState extends State<_LuxuryBorrowCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final book = widget.loan.book;
    if (book == null) return const SizedBox.shrink();

    // Logika Status UI
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (widget.loan.status) {
      case 'pending':
        statusColor = Colors.blue;
        statusText = "Tunggu Persetujuan";
        statusIcon = Icons.hourglass_empty_rounded;
        break;
      case 'dipinjam':
        statusColor = Colors.orange;
        statusText = "Sedang Dipinjam";
        statusIcon = Icons.menu_book_rounded;
        break;
      case 'dikembalikan':
        statusColor = Colors.green;
        statusText = "Sudah Kembali";
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case 'ditolak':
        statusColor = Colors.red;
        statusText = "Pinjaman Ditolak";
        statusIcon = Icons.cancel_outlined;
        break;
      case 'hilang':
        statusColor = Colors.deepOrange;
        statusText = "Buku Hilang";
        statusIcon = Icons.report_problem_rounded;
        break;
      default:
        statusColor = Colors.grey;
        statusText = widget.loan.status;
        statusIcon = Icons.info_outline;
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 20),
        transform:
            _isPressed ? (Matrix4.identity()..scale(0.97)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: statusColor.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Bagian Gambar Buku
              Hero(
                tag: 'loan-${widget.loan.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                  ),
                  child: Image.network(
                    book.imageUrl, // Sudah diperbaiki dari coverUrl ke imageUrl
                    width: 110,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) => Container(
                          width: 110,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.book, color: Colors.grey),
                        ),
                  ),
                ),
              ),

              // Bagian Info Buku
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _statusChip(statusText, statusColor, statusIcon),
                      const SizedBox(height: 12),
                      Text(
                        book.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: const Color(0xFF1A237E),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        book.author,
                        style: GoogleFonts.poppins(
                          color: Colors.blueGrey,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),

                      // Tombol Lapor Hilang hanya muncul jika buku berstatus 'dipinjam'
                      if (widget.loan.status == 'dipinjam') ...[
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Lapor jika buku hilang:",
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            IconButton(
                              onPressed: widget.onReport,
                              icon: const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
