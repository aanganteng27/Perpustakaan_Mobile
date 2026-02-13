import 'dart:convert';
import 'dart:ui';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class FinesPage extends StatefulWidget {
  final String userId;

  const FinesPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<FinesPage> createState() => _FinesPageState();
}

class _FinesPageState extends State<FinesPage> {
  List fines = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchFines();
  }

  Future<void> fetchFines() async {
    final apiUrl =
        'http://192.168.100.26:8000/api/fines?user_id=${widget.userId}';
    debugPrint('📤 GET $apiUrl');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          fines = decoded['data'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Gagal mengambil data (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Gagal terhubung ke server';
      });
    }
  }

  void openReceipt(int fineId) {
    // URL kuitansi PDF
    final url = 'http://192.168.100.26:8000/admin/fines/receipt/$fineId';

    debugPrint('🔗 Mencoba membuka PDF via HTML Window: $url');

    try {
      // Menggunakan dart:html window.open untuk menembus batasan sandboxed frame
      // '_blank' memaksa buka di tab baru
      html.window.open(url, '_blank');
    } catch (e) {
      debugPrint('Error menggunakan dart:html: $e');
      // Fallback menggunakan url_launcher jika terjadi kendala
      _fallbackLaunch(url);
    }
  }

  Future<void> _fallbackLaunch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal membuka kuitansi')));
      }
    }
  }

  String formatCurrency(dynamic amount) {
    if (amount == null) return 'Rp0';
    return 'Rp${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'KEWAJIBAN FINANSIAL',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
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
                  Color(0xFF1E1E2C),
                  Color(0xFF2D1B1B),
                ],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withOpacity(0.05),
              ),
            ),
          ),
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              )
              : errorMessage != null
              ? _buildErrorState()
              : fines.isEmpty
              ? _buildEmptyState()
              : _buildFinesList(),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 50,
          ),
          const SizedBox(height: 16),
          Text(
            errorMessage!,
            style: GoogleFonts.poppins(color: Colors.white54),
          ),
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
            Icon(
              Icons.verified_user_rounded,
              size: 80,
              color: Colors.greenAccent.withOpacity(0.1),
            ),
            const SizedBox(height: 24),
            Text(
              'Status Finansial Bersih',
              style: GoogleFonts.poppins(
                color: Colors.white38,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinesList() {
    return RefreshIndicator(
      onRefresh: fetchFines,
      backgroundColor: const Color(0xFF0F172A),
      color: Colors.redAccent,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 140, 20, 40),
        itemCount: fines.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, i) {
          final fine = fines[i];
          final bool isPaid = fine['status'] == 'sudah_dibayar';

          return FadeInLeft(
            duration: Duration(milliseconds: 500 + (i * 100)),
            child: _FineCard(
              title:
                  fine['loan']?['book']?['title'] ?? 'Koleksi Tidak Diketahui',
              amount: formatCurrency(fine['amount']),
              status: fine['status'] ?? 'belum_dibayar',
              isPaid: isPaid,
              onReceiptTap: () => openReceipt(fine['id']),
            ),
          );
        },
      ),
    );
  }
}

class _FineCard extends StatefulWidget {
  final String title;
  final String amount;
  final String status;
  final bool isPaid;
  final VoidCallback onReceiptTap;

  const _FineCard({
    required this.title,
    required this.amount,
    required this.status,
    required this.isPaid,
    required this.onReceiptTap,
  });

  @override
  State<_FineCard> createState() => _FineCardState();
}

class _FineCardState extends State<_FineCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        widget.isPaid ? Colors.greenAccent : Colors.redAccent;
    final String statusLabel = widget.isPaid ? 'LUNAS' : 'BELUM DIBAYAR';

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.98),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.08),
                      Colors.white.withOpacity(0.03),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: statusColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  statusLabel,
                                  style: GoogleFonts.poppins(
                                    color: statusColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                if (widget.isPaid) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.greenAccent,
                                    size: 12,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.amount,
                              style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (widget.isPaid)
                        GestureDetector(
                          onTap: widget.onReceiptTap,
                          child: FadeInRight(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.greenAccent.withOpacity(0.1),
                                border: Border.all(
                                  color: Colors.greenAccent.withOpacity(0.3),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.greenAccent.withOpacity(0.1),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.print_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        )
                      else
                        Icon(
                          Icons.pending_actions_rounded,
                          color: Colors.white.withOpacity(0.1),
                          size: 30,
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
}
