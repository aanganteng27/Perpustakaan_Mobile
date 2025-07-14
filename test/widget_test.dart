import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:perpustakaan_app/main.dart';

void main() {
  testWidgets('Basic app smoke test', (WidgetTester tester) async {
    // Build the app widget (main app)
    await tester.pumpWidget(const PerpustakaanApp());

    // Karena awal route adalah SplashScreen, cek ada CircularProgressIndicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Tunggu SplashScreen selesai navigasi otomatis
    await tester.pumpAndSettle();

    // Setelah splash selesai, seharusnya muncul LandingScreen dengan teks "Landing"
    // (Catatan: Sesuaikan kalau kamu sudah buat teks khas di LandingScreen)
    expect(find.textContaining('Landing'), findsWidgets);
  });
}
