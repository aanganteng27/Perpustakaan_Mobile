class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final String ebookUrl;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.imageUrl,
    required this.ebookUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['id'] ?? '').toString(),
      title: json['title'] ?? 'Judul Tidak Diketahui',
      author: json['author'] ?? 'Penulis Tidak Diketahui',
      description: json['description'] ?? '-',
      imageUrl: _resolveImageUrl(json),
      ebookUrl: _resolveEbookUrl(json),
    );
  }

  static const String baseUrl = 'http://192.168.100.26:8000';

  static String _resolveImageUrl(Map<String, dynamic> json) {
    final raw = json['cover'];
    if (raw == null || raw.toString().isEmpty) return '';
    final filename = raw.toString().split('/').last;
    return '$baseUrl/cover/$filename';
  }

  static String _resolveEbookUrl(Map<String, dynamic> json) {
    final raw = json['ebook_url'];
    if (raw == null || raw.toString().isEmpty) return '';
    final filename = raw.toString().split('/').last;
    return '$baseUrl/ebook/$filename';
  }

  factory Book.empty() {
    return Book(
      id: '',
      title: '',
      author: '',
      description: '',
      imageUrl: '',
      ebookUrl: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'imageUrl': imageUrl,
      'ebookUrl': ebookUrl,
    };
  }
}
