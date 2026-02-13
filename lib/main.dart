import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/book.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';

import 'screens/splash_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/book_detail_screen.dart';
import 'screens/fines_page.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const PerpustakaanApp(),
    ),
  );
}

class PerpustakaanApp extends StatelessWidget {
  const PerpustakaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Perpustakaan Digital',
      themeMode: themeProvider.themeMode,

      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFF9F9FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 16)),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 16)),
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/landing': (context) => const LandingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
      },

      onGenerateRoute: (settings) {
        // DASHBOARD
        if (settings.name == '/dashboard') {
          if (authProvider.userId.isEmpty) {
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          }
          return MaterialPageRoute(
            builder:
                (_) =>
                    const DashboardScreen(), // <-- userId diambil di dalam DashboardScreen
          );
        }

        // BOOK DETAIL
        if (settings.name == '/bookDetail') {
          final book = settings.arguments as Book;
          return MaterialPageRoute(
            builder: (_) => BookDetailScreen(book: book),
          );
        }

        // FINES PAGE
        if (settings.name == '/fines') {
          final args = settings.arguments;
          if (args == null || args.toString().isEmpty) {
            return MaterialPageRoute(
              builder:
                  (_) => const Scaffold(
                    body: Center(child: Text('User ID tidak valid')),
                  ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => FinesPage(userId: args.toString()),
          );
        }

        // PROFILE SCREEN
        if (settings.name == '/profile') {
          if (authProvider.userId.isEmpty) {
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          }
          return MaterialPageRoute(
            builder:
                (_) =>
                    const ProfileScreen(), // <-- userId diambil di dalam ProfileScreen
          );
        }

        return null;
      },
    );
  }
}
