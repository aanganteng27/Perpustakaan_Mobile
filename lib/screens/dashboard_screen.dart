import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/book.dart';
import '../models/borrow_history.dart';
import '../services/book_service.dart';
import '../services/loan_service.dart';
import '../services/user_service.dart';
import '../services/statistics_service.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'book_list_screen.dart';
import 'borrow_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userId;

  const DashboardScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  List<Book> books = [];
  List<BorrowHistory> borrowHistory = [];
  Map<String, String> user = {};
  bool _isLoading = true;
  Map<String, dynamic>? chartData;

  final List<String> _pageTitles = ['Beranda', 'Buku', 'Pinjam', 'Profil'];

  @override
  void initState() {
    super.initState();
    fetchData();
    fetchChart();
  }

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
      setState(() => books = fetchedBooks);
    } catch (e) {
      _showSnackBar('Gagal memuat buku');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> fetchBorrowHistory() async {
    try {
      final history = await LoanService.fetchUserLoans(widget.userId);
      setState(() => borrowHistory = history);
    } catch (e) {
      _showSnackBar('Gagal memuat riwayat');
    }
  }

  Future<void> fetchUserData() async {
    try {
      final data = await UserService.getUser(widget.userId);
      setState(() {
        user = data.map((k, v) => MapEntry(k.toString(), v.toString()));
      });
    } catch (e) {
      _showSnackBar('Gagal memuat data pengguna');
    }
  }

  Future<void> fetchChart() async {
    try {
      final data = await StatisticsService.fetchChartData();
      setState(() {
        chartData = data;
      });
    } catch (e) {
      debugPrint('Gagal memuat grafik: $e');
    }
  }

  void pinjamBuku(Book book) async {
    final alreadyBorrowed = borrowHistory.any(
      (h) => h.book.id == book.id && h.returnDate == null,
    );

    if (alreadyBorrowed) {
      _showSnackBar('Buku "${book.title}" sedang dipinjam.');
      return;
    }

    try {
      await LoanService.createLoan(book.id, widget.userId);
      setState(() {
        borrowHistory.add(
          BorrowHistory(id: 'dummy', book: book, borrowDate: DateTime.now()),
        );
      });
      _showSnackBar('Berhasil meminjam buku "${book.title}"!');
    } catch (e) {
      _showSnackBar('Gagal meminjam buku');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildHomePage() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '👋 Selamat Datang di Perpustakaan Digital!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '📚 Rekomendasi Buku',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              SizedBox(
                height: 230,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Container(
                      width: 150,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child:
                                book.imageUrl.isNotEmpty
                                    ? Image.network(
                                      book.imageUrl,
                                      height: 120,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (_, __, ___) => Container(
                                            height: 120,
                                            color: Colors.grey[300],
                                            child: const Icon(
                                              Icons.broken_image,
                                              color: Colors.black38,
                                            ),
                                          ),
                                    )
                                    : Container(
                                      height: 120,
                                      color: Colors.grey[300],
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.black26,
                                      ),
                                    ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              book.author,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 32),
            const Text(
              '📊 Statistik Peminjaman Buku',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            if (chartData != null && chartData!['labels'] != null)
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY:
                        (chartData!['values'] as List)
                            .map((v) => (v as num).toDouble())
                            .reduce((a, b) => a > b ? a : b) +
                        5,
                    barGroups: List.generate(
                      chartData!['labels'].length,
                      (index) => BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY:
                                (chartData!['values'][index] as num).toDouble(),
                            color: Colors.blueAccent,
                            width: 16,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    ),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            return Text(
                              chartData!['labels'][value.toInt()].substring(5),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black87,
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(show: false),
                  ),
                ),
              )
            else
              const Text(
                'Belum ada data grafik.',
                style: TextStyle(color: Colors.black54),
              ),
          ],
        ),
      ),
    );
  }

  Widget _getSelectedPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return BookListScreen(
          books: books,
          borrowHistory: borrowHistory,
          isLoading: _isLoading,
          onBorrow: pinjamBuku,
          userId: widget.userId,
        );
      case 2:
        return BorrowScreen(userId: widget.userId);
      case 3:
        return ProfileScreen(
          user: {
            ...user,
            'country': 'Indonesia',
            'institution': 'International Women University',
          },
          loans: borrowHistory,
          onLogout:
              () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (_) => false),
        );
      default:
        return _buildHomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        title: Text(_pageTitles[_selectedIndex]),
        centerTitle: true,
        actions:
            _selectedIndex == 1
                ? [
                  IconButton(
                    icon: const Icon(Icons.history, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HistoryScreen(userId: widget.userId),
                        ),
                      );
                    },
                  ),
                ]
                : null,
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF0D47A1),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1976D2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.library_books, size: 40, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    'Menu Perpustakaan',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(Icons.home, 'Beranda', 0),
            _buildDrawerItem(Icons.menu_book, 'Buku', 1),
            _buildDrawerItem(Icons.assignment, 'Pinjam', 2),
            _buildDrawerItem(Icons.person, 'Profil', 3),
          ],
        ),
      ),
      body: _getSelectedPage(),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      selected: _selectedIndex == index,
      selectedTileColor: Colors.white24,
      onTap: () {
        Navigator.pop(context);
        setState(() => _selectedIndex = index);
      },
    );
  }
}
