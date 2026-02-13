import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../models/loan.dart';
import '../services/loan_service.dart';
import '../providers/auth_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Loan> borrowHistories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBorrowHistory();
  }

  Future<void> _fetchBorrowHistory() async {
    setState(() => isLoading = true);
    try {
      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      final histories = await LoanService.fetchUserLoans(userId);
      setState(() {
        borrowHistories = histories;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching borrow history: $e');
      setState(() {
        borrowHistories = [];
        isLoading = false;
      });
    }
  }

  // Update: Sekarang menerima DateTime? sesuai dengan model Loan kamu
  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'ARSIP PEMINJAMAN',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(color: Colors.black.withOpacity(0.1)),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF1E293B),
                  Color(0xFF0F172A),
                ],
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(0.03),
              ),
            ),
          ),
          isLoading
              ? const Center(
                child: CircularProgressIndicator(
                  color: Colors.blueAccent,
                  strokeWidth: 2,
                ),
              )
              : borrowHistories.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeInUp(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.03),
              ),
              child: Icon(
                Icons.auto_stories_outlined,
                size: 60,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum ada jejak literasi.',
              style: GoogleFonts.poppins(
                color: Colors.white24,
                fontSize: 14,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return RefreshIndicator(
      onRefresh: _fetchBorrowHistory,
      backgroundColor: const Color(0xFF0F172A),
      color: Colors.blueAccent,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 140, 20, 40),
        itemCount: borrowHistories.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final history = borrowHistories[index];

          Color statusColor;
          IconData statusIcon;
          String statusTitle;

          switch (history.status.toLowerCase()) {
            case 'dipinjam':
            case 'pending':
              statusColor = Colors.amberAccent;
              statusIcon = Icons.hourglass_empty_rounded;
              statusTitle = 'DALAM DEKAPAN';
              break;
            case 'dikembalikan':
              statusColor = Colors.tealAccent;
              statusIcon = Icons.check_circle_outline_rounded;
              statusTitle = 'TELAH KEMBALI';
              break;
            case 'lunas':
              statusColor = Colors.blueAccent;
              statusIcon = Icons.verified_rounded;
              statusTitle = 'STATUS BERSIH';
              break;
            case 'hilang':
              statusColor = Colors.redAccent;
              statusIcon = Icons.warning_amber_rounded;
              statusTitle = 'HILANG JEJAK';
              break;
            default:
              statusColor = Colors.white38;
              statusIcon = Icons.help_outline_rounded;
              statusTitle = 'TAK TERDEFINISI';
          }

          return FadeInUp(
            duration: Duration(milliseconds: 600 + (index * 100)),
            child: _HistoryCard(
              history: history,
              color: statusColor,
              icon: statusIcon,
              statusTitle: statusTitle,
              formatDate: _formatDate,
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final Loan history;
  final Color color;
  final IconData icon;
  final String statusTitle;
  final String Function(DateTime?)
  formatDate; // Update: Callback pakai DateTime?

  const _HistoryCard({
    required this.history,
    required this.color,
    required this.icon,
    required this.statusTitle,
    required this.formatDate,
  });

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatusTag(),
                          Text(
                            'ID-${widget.history.id.toString().padLeft(4, '0')}',
                            style: GoogleFonts.ibmPlexMono(
                              color: Colors.white10,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        widget.history.book?.title ?? 'Tanpa Judul',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            // Update: Menggunakan borrowedAt sesuai model kamu
                            _buildDateColumn(
                              'PINJAM',
                              widget.history.borrowedAt,
                            ),
                            const Spacer(),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withOpacity(0.05),
                            ),
                            const Spacer(),
                            _buildDynamicDateColumn(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 14, color: widget.color),
          const SizedBox(width: 8),
          Text(
            widget.statusTitle,
            style: GoogleFonts.poppins(
              color: widget.color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateColumn(String label, DateTime? date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white24,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.formatDate(date),
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicDateColumn() {
    String label = 'BATAS';
    DateTime? dateVal = widget.history.dueDate;

    if (widget.history.status.toLowerCase() == 'dikembalikan') {
      label = 'KEMBALI';
      dateVal =
          widget
              .history
              .returnedAt; // Menggunakan returnedAt jika sudah kembali
    } else if (widget.history.status.toLowerCase() == 'hilang') {
      label = 'DILAPORKAN';
      dateVal = widget.history.returnedAt;
    } else if (widget.history.status.toLowerCase() == 'dipinjam' ||
        widget.history.status.toLowerCase() == 'pending') {
      label = 'ESTIMASI';
      // Menampilkan text "Sedang Aktif" jika belum ada dueDate (misal: pending)
      if (dateVal == null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.amberAccent.withOpacity(0.5),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sedang Proses',
              style: GoogleFonts.poppins(
                color: Colors.amberAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white24,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.formatDate(dateVal),
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
