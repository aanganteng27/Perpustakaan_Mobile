class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final String ebookUrl;
  final int stock;
  final String isbn;
  final String year;
  final String category;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.imageUrl,
    required this.ebookUrl,
    required this.stock,
    required this.isbn,
    required this.year,
    required this.category,
  });

  // Base URL backend Laravel
  static const String baseUrl = 'http://192.168.100.26:8000';

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['id'] ?? '').toString(),
      title: json['title'] ?? 'Judul Tidak Diketahui',
      author: json['author'] ?? 'Penulis Tidak Diketahui',
      description: json['description'] ?? 'Tidak ada deskripsi.',
      imageUrl: _resolveImageUrl(json),
      ebookUrl: _resolveEbookUrl(json),
      stock: int.tryParse(json['stock'].toString()) ?? 0,
      isbn: json['isbn'] ?? '-',
      year: json['year']?.toString() ?? '-',
      category: json['category'] ?? 'Umum',
    );
  }

  static String _resolveImageUrl(Map<String, dynamic> json) {
    // Backend mengirimkan data lewat key 'cover_url' atau 'cover'
    final raw = json['cover_url'] ?? json['cover'];
    if (raw == null || raw.toString().isEmpty) return '';

    String path = raw.toString();

    // PRODUCTION STRATEGY:
    // Kita arahkan semua request gambar ke rute API custom: /api/cover/{filename}
    // Ini memastikan gambar mendapatkan header CORS dari Laravel.

    // Ambil nama filenya saja (contoh: harry_potter.jpg)
    final filename = path.split('/').last;

    // Jika path yang diterima sudah berupa URL lengkap (mengandung http)
    if (path.startsWith('http')) {
      // Kita bersihkan URL-nya dan arahkan ke endpoint API cover kita
      // Replace localhost ke IP agar bisa diakses device lain
      String cleanUrl = path.replaceAll('localhost', '192.168.100.26');

      // Jika URL sudah mengarah ke /api/cover, biarkan.
      // Jika masih mengarah ke /storage, kita belokkan ke /api/cover.
      if (!cleanUrl.contains('/api/cover/')) {
        return '$baseUrl/api/cover/$filename';
      }
      return cleanUrl;
    }

    // Jika hanya nama file yang dikirim dari JSON
    return '$baseUrl/api/cover/$filename';
  }

  static String _resolveEbookUrl(Map<String, dynamic> json) {
    final raw = json['ebook_url'];
    if (raw == null || raw.toString().isEmpty) return '';

    String path = raw.toString();
    if (path.startsWith('http')) {
      return path.replaceAll('localhost', '192.168.100.26');
    }

    final filename = path.split('/').last;
    return '$baseUrl/api/ebooks/$filename';
  }

  factory Book.empty() {
    return Book(
      id: '',
      title: '',
      author: '',
      description: '',
      imageUrl: '',
      ebookUrl: '',
      stock: 0,
      isbn: '',
      year: '',
      category: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'imageUrl': imageUrl,
      'ebook_url': ebookUrl,
      'stock': stock,
      'isbn': isbn,
      'year': year,
      'category': category,
    };
  }
}
