import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui'; // Untuk efek blur/glossy
import '../models/book.dart';
import '../models/loan.dart';
import '../services/book_service.dart';
import '../services/loan_service.dart';
import '../services/user_service.dart';
import '../widgets/category_section.dart'; // IMPORT WIDGET BARU
import 'book_list_screen.dart';
import 'borrow_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import '../providers/auth_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  List<Book> books = [];
  List<Book> filteredBooks = []; // Untuk fitur search
  List<Loan> borrowHistory = [];
  Map<String, dynamic> user = {};
  bool _isLoading = true;
  bool _isSearching = false;

  // LOGIC BARU UNTUK FILTER KATEGORI DI DASHBOARD
  String _selectedCategory = "Semua";

  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  final List<String> _pageTitles = [
    'BERANDA AyoBaca',
    'JELAJAH BUKU',
    'PINJAMAN SAYA',
    'PROFIL PENGGUNA',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchData();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // --- LOGIC SECTION (UNTOUCHED CORE) ---
  Future<void> fetchData() async {
    try {
      await Future.wait([fetchBooks(), fetchBorrowHistory(), fetchUserData()]);
    } catch (e) {
      debugPrint('FetchData error: $e');
    }
  }

  Future<void> fetchBooks() async {
    try {
      final fetchedBooks = await BookService.fetchBooks();
      setState(() {
        books = fetchedBooks;
        filteredBooks = fetchedBooks;
      });
    } catch (e) {
      _showSnackBar('Gagal memuat buku');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> fetchBorrowHistory() async {
    try {
      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      final history = await LoanService.fetchUserLoans(userId);
      setState(() => borrowHistory = history);
    } catch (e) {
      debugPrint('Gagal memuat riwayat pinjaman: $e');
      setState(() => borrowHistory = []);
    }
  }

  Future<void> fetchUserData() async {
    try {
      final userId = Provider.of<AuthProvider>(context, listen: false).userId;
      final data = await UserService.getUser(userId);
      setState(() => user = data);
    } catch (e) {
      debugPrint('Gagal memuat data pengguna: $e');
      setState(() => user = {});
    }
  }

  void pinjamBuku(Book book) async {
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    final alreadyBorrowed = borrowHistory.any(
      (h) =>
          h.book?.id == book.id &&
          (h.status == 'dipinjam' || h.status == 'pending'),
    );

    if (alreadyBorrowed) {
      _showSnackBar(
        'Buku "${book.title}" sedang dalam proses pinjam/dipinjam.',
      );
      return;
    }

    try {
      await LoanService.createLoan(book.id, userId);
      await fetchBorrowHistory();
      _showSnackBar('Berhasil mengajukan pinjaman buku "${book.title}"!');
    } catch (e) {
      _showSnackBar('Gagal meminjam buku');
    }
  }

  // --- SEARCH LOGIC ---
  void _runSearch(String query) {
    setState(() {
      filteredBooks =
          books
              .where(
                (book) =>
                    book.title.toLowerCase().contains(query.toLowerCase()) ||
                    book.author.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1E3A8A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  // UPDATE: Logic filter sekarang mengubah state lokal untuk CategorySection
  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _showSnackBar("Menampilkan kategori $category");
  }

  // --- UI COMPONENTS ---

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    List<Color> colors,
  ) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon) {
    // Variabel untuk mengecek apakah chip ini sedang dipilih
    bool isSelected = _selectedCategory == label;

    return GestureDetector(
      onTap: () => _filterByCategory(label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Chip(
          avatar: Icon(
            icon,
            size: 18,
            color: isSelected ? Colors.white : const Color(0xFF1E3A8A),
          ),
          label: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF1E3A8A),
            ),
          ),
          backgroundColor: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
          side: BorderSide(color: Colors.blue.shade100),
          elevation: 4,
          shadowColor: Colors.black12,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildHomePage() {
    final recommendedBooks = books.take(5).toList();
    final activeLoans =
        borrowHistory.where((h) => h.status == 'dipinjam').length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FIXED MODERN CURVED WELCOME HEADER
          Stack(
            children: [
              Container(
                height: 180,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
              Positioned(
                top: -50,
                right: -50,
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: Colors.white.withOpacity(0.1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.blue.shade50,
                                backgroundImage:
                                    user['profile_image'] != null
                                        ? NetworkImage(user['profile_image'])
                                        : null,
                                child:
                                    user['profile_image'] == null
                                        ? const Text(
                                          "👋",
                                          style: TextStyle(fontSize: 24),
                                        )
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Halo, ${user['name'] ?? 'Pembaca'}!',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Siap menjelajahi ilmu hari ini?',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.verified_user_rounded,
                              color: Colors.amberAccent,
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktivitas Kamu',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 130,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildStatCard(
                        'Pinjaman Aktif',
                        activeLoans.toString(),
                        Icons.auto_stories,
                        [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
                      ),
                      const SizedBox(width: 15),
                      _buildStatCard(
                        'Koleksi Buku',
                        books.length.toString(),
                        Icons.library_books,
                        [const Color(0xFF0EA5E9), const Color(0xFF2563EB)],
                      ),
                      const SizedBox(width: 15),
                      _buildStatCard(
                        'Total Pinjaman',
                        borrowHistory.length.toString(),
                        Icons.history,
                        [const Color(0xFF10B981), const Color(0xFF059669)],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  'Telusuri Kategori',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 15),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('Semua', Icons.grid_view_rounded),
                      _buildCategoryChip('Teknologi', Icons.terminal),
                      _buildCategoryChip('Novel', Icons.auto_stories_outlined),
                      _buildCategoryChip('Sains', Icons.biotech_outlined),
                      _buildCategoryChip('Bisnis', Icons.trending_up),
                    ],
                  ),
                ),
                const SizedBox(height: 35),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rekomendasi Utama',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E3A8A),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectedIndex = 1),
                      child: Text(
                        'Lihat Semua',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 260,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: recommendedBooks.length,
                    itemBuilder: (context, index) {
                      final book = recommendedBooks[index];
                      return GestureDetector(
                        onTap: () => pinjamBuku(book),
                        child: Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 20, bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                  child: Image.network(
                                    book.imageUrl,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, __, ___) => Container(
                                          color: Colors.blue.shade50,
                                          child: const Icon(
                                            Icons.book,
                                            color: Colors.blue,
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      book.author,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // --- INTEGRASI BARU: CATEGORY SECTION DINAMIS ---
                const SizedBox(height: 10),
                CategorySection(
                  selectedCategory: _selectedCategory,
                  allBooks: books,
                ),

                // ------------------------------------------------
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return BookListScreen(
          books: filteredBooks, // Menggunakan filteredBooks untuk search
          borrowHistory: borrowHistory,
          isLoading: _isLoading,
          onBorrow: pinjamBuku,
        );
      case 2:
        return const BorrowScreen();
      case 3:
        return const ProfileScreen();
      default:
        return _buildHomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1E3A8A)),
        title:
            _isSearching
                ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Cari judul atau penulis...',
                    border: InputBorder.none,
                  ),
                  style: GoogleFonts.plusJakartaSans(fontSize: 16),
                  onChanged: _runSearch,
                )
                : ShaderMask(
                  shaderCallback:
                      (bounds) => const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                      ).createShader(bounds),
                  child: Text(
                    _pageTitles[_selectedIndex],
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
        centerTitle: true,
        actions: [
          if (_selectedIndex == 1) ...[
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                    filteredBooks = books;
                  }
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.history_rounded),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              },
              tooltip: 'Riwayat Pinjaman',
            ),
          ],
          const SizedBox(width: 10),
        ],
      ),
      drawer: Drawer(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E3A8A), Color(0xFF1E1E2D)],
            ),
          ),
          child: Column(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white12)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white24,
                        backgroundImage:
                            user['profile_image'] != null
                                ? NetworkImage(user['profile_image'])
                                : null,
                        child:
                            user['profile_image'] == null
                                ? const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 40,
                                )
                                : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user['name'] ?? 'Pembaca Tamu',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildDrawerItem(Icons.dashboard_rounded, 'Dashboard', 0),
              _buildDrawerItem(Icons.auto_stories_rounded, 'Katalog Buku', 1),
              _buildDrawerItem(
                Icons.bookmark_added_rounded,
                'Pinjaman Saya',
                2,
              ),
              _buildDrawerItem(Icons.manage_accounts_rounded, 'Profil Akun', 3),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'AyoBaca_PerpustakaanDigital',
                  style: TextStyle(color: Colors.white24, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _getSelectedPage(),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    bool isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.blue.shade300 : Colors.white70,
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          Navigator.pop(context);
          setState(() {
            _selectedIndex = index;
            _isSearching = false; // Reset search saat pindah menu
          });
        },
      ),
    );
  }
}
