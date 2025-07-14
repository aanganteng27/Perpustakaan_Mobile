import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class FinesPage extends StatefulWidget {
  const FinesPage({Key? key}) : super(key: key);

  @override
  State<FinesPage> createState() => _FinesPageState();
}

class _FinesPageState extends State<FinesPage> {
  List fines = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFines();
  }

  Future<void> fetchFines() async {
    const apiUrl = 'http://192.168.100.26:8000/api/fines';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          fines = data;
          isLoading = false;
        });
      } else {
        throw Exception('Gagal mengambil data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server')),
      );
    }
  }

  Future<void> payFine(int fineId, Map<String, dynamic> body) async {
    final url = Uri.parse('http://192.168.100.26:8000/api/fines/pay/$fineId');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Pembayaran berhasil!')));
        fetchFines(); // refresh data
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membayar: ${data['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan saat membayar')),
      );
    }
  }

  Future<void> showPaymentDialog(int fineId) async {
    String selectedMethod = 'tunai';
    final additionalData = <String, String>{};

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pilih Metode Pembayaran"),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: selectedMethod,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
                      DropdownMenuItem(
                        value: 'transfer',
                        child: Text('Transfer Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'e-wallet',
                        child: Text('E-Wallet'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedMethod = value!;
                      });
                    },
                  ),
                  if (selectedMethod == 'transfer') ...[
                    TextField(
                      decoration: const InputDecoration(labelText: 'Nama Bank'),
                      onChanged: (val) => additionalData['bank_name'] = val,
                    ),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'No. Rekening',
                      ),
                      onChanged: (val) => additionalData['bank_account'] = val,
                    ),
                  ],
                  if (selectedMethod == 'e-wallet') ...[
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Tipe E-Wallet',
                      ),
                      onChanged: (val) => additionalData['ewallet_type'] = val,
                    ),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'No. E-Wallet',
                      ),
                      onChanged:
                          (val) => additionalData['ewallet_number'] = val,
                    ),
                  ],
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                final body = {
                  'payment_method': selectedMethod,
                  ...additionalData,
                };
                Navigator.pop(context);
                payFine(fineId, body);
              },
              child: const Text("Bayar"),
            ),
          ],
        );
      },
    );
  }

  void openReceipt(int fineId) async {
    final url = 'http://192.168.100.26:8000/admin/fines/receipt/$fineId';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka struk.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text('Daftar Denda'),
        backgroundColor: Colors.blueAccent.shade700,
        foregroundColor: Colors.white,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : fines.isEmpty
              ? const Center(child: Text('Tidak ada data denda.'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: fines.length,
                itemBuilder: (context, index) {
                  final fine = fines[index];
                  final fineId = fine['id'];
                  final bookTitle =
                      fine['loan']?['book']?['title'] ?? 'Judul tidak tersedia';
                  final amount = fine['amount'] ?? 0;
                  final status = fine['status'] ?? 'unknown';

                  final isPaid = status.toLowerCase() == 'sudah_dibayar';

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Colors.white,
                    elevation: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  bookTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isPaid ? Colors.green : Colors.orange,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isPaid ? 'Lunas' : 'Belum Lunas',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Jumlah Denda: Rp$amount',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child:
                                isPaid
                                    ? OutlinedButton.icon(
                                      onPressed: () => openReceipt(fineId),
                                      icon: const Icon(Icons.receipt),
                                      label: const Text("Cetak Struk"),
                                    )
                                    : ElevatedButton.icon(
                                      onPressed:
                                          () => showPaymentDialog(fineId),
                                      icon: const Icon(Icons.payment),
                                      label: const Text("Bayar Sekarang"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
