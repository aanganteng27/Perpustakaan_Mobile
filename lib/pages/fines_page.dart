import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Fine {
  final int id;
  final String bookTitle;
  final double amount;
  final String status;

  Fine({
    required this.id,
    required this.bookTitle,
    required this.amount,
    required this.status,
  });

  factory Fine.fromJson(Map<String, dynamic> json) {
    return Fine(
      id: json['id'],
      bookTitle: json['book_title'] ?? 'Judul tidak tersedia',
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
    );
  }
}

class FinesPage extends StatefulWidget {
  const FinesPage({super.key});

  @override
  State<FinesPage> createState() => _FinesPageState();
}

class _FinesPageState extends State<FinesPage> {
  late Future<List<Fine>> finesFuture;

  @override
  void initState() {
    super.initState();
    finesFuture = fetchFines();
  }

  Future<List<Fine>> fetchFines() async {
    final url = Uri.parse('http://127.0.0.1:8000/api/fines');
    // Ganti dengan URL API Laravel kamu

    // Jika API butuh token otentikasi, tambahkan header 'Authorization' di sini

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Fine.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data denda');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Denda')),
      body: FutureBuilder<List<Fine>>(
        future: finesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada denda.'));
          }

          final fines = snapshot.data!;

          return ListView.builder(
            itemCount: fines.length,
            itemBuilder: (context, index) {
              final fine = fines[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(fine.bookTitle),
                  subtitle: Text(
                    'Jumlah: Rp ${fine.amount.toStringAsFixed(0)}\nStatus: ${fine.status}',
                  ),
                  isThreeLine: true,
                  trailing:
                      fine.status == 'unpaid'
                          ? ElevatedButton(
                            onPressed: () {
                              // TODO: Navigasi ke halaman bayar denda / proses pembayaran
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Fitur bayar denda belum tersedia',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Bayar'),
                          )
                          : const Icon(Icons.check, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
