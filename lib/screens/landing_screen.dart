import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    // Kontroler untuk background neural
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    // Kontroler untuk icon melayang
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Kontroler untuk efek kilau (shimmer) tombol
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          // 1. NEURAL MESH BACKGROUND
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                return CustomPaint(
                  painter: NeuralBackgroundPainter(_bgController.value),
                );
              },
            ),
          ),

          // 2. AMBIENT GLOW EFFECTS
          _buildAmbientGlow(Alignment.topRight, const Color(0xFF1E40AF)),
          _buildAmbientGlow(Alignment.bottomLeft, const Color(0xFF3B82F6)),

          // 3. MAIN CONTENT
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),

                // DYNAMIC ANIMATED ICON
                Center(
                  child: AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(
                          0,
                          15 * math.sin(_floatController.value * math.pi),
                        ),
                        child: _buildDynamicIcon(),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 40),

                // TYPOGRAPHY
                FadeInDown(
                  duration: const Duration(milliseconds: 1000),
                  child: Column(
                    children: [
                      Text(
                        'AyoBaca',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 58,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -2,
                          height: 1,
                        ),
                      ),
                      ShaderMask(
                        shaderCallback:
                            (bounds) => const LinearGradient(
                              colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                            ).createShader(bounds),
                        child: Text(
                          'Perpustakaan Digital',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            letterSpacing: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                FadeIn(
                  delay: const Duration(milliseconds: 800),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: Text(
                      'Pusat pengetahuan digital masa depan.\nEksplorasi tanpa batas, di mana saja.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        color: Colors.white54,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // 4. ACTION BUTTONS
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 40,
                  ),
                  child: Column(
                    children: [
                      FadeInUp(
                        duration: const Duration(milliseconds: 800),
                        child: _buildMainButton(context),
                      ),
                      const SizedBox(height: 20),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1000),
                        child: _buildSecondaryButton(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmbientGlow(Alignment alignment, Color color) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            // FIX: Diganti dari 'shadows' ke 'boxShadow'
            BoxShadow(
              color: color.withOpacity(0.12),
              blurRadius: 100,
              spreadRadius: 50,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing Ring
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 1.0, end: 1.2),
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Container(
              width: 140 * value,
              height: 140 * value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(
                    0xFF3B82F6,
                  ).withOpacity(0.2 * (1.5 - value)),
                  width: 2,
                ),
              ),
            );
          },
          onEnd: () {}, // Memicu animasi pulse manual jika package bermasalah
        ),
        // Inner Glass Circle
        ClipRRect(
          borderRadius: BorderRadius.circular(70),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white10),
              ),
              child: const Icon(
                LucideIcons.library,
                size: 45,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/login'),
      child: Container(
        width: double.infinity,
        height: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // FIX: Manual Shimmer Animation untuk menghindari error 'infinite'
              AnimatedBuilder(
                animation: _shimmerController,
                builder: (context, child) {
                  return Positioned(
                    left: -150 + (_shimmerController.value * 500),
                    top: 0,
                    bottom: 0,
                    width: 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0),
                            Colors.white.withOpacity(0.2),
                            Colors.white.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Masuk Ke AyoBaca',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      LucideIcons.arrowRight,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/register'),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
          color: Colors.white.withOpacity(0.03),
        ),
        child: Center(
          child: Text(
            'Buat Akun Baru',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class NeuralBackgroundPainter extends CustomPainter {
  final double value;
  NeuralBackgroundPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint =
        Paint()
          ..strokeWidth = 0.5
          ..style = PaintingStyle.stroke;

    final points = <Offset>[];
    for (int i = 0; i < 25; i++) {
      final x =
          size.width *
          (random.nextDouble() + 0.1 * math.sin(value * 2 * math.pi + i)).clamp(
            0,
            1,
          );
      final y =
          size.height *
          (random.nextDouble() + 0.1 * math.cos(value * 2 * math.pi + i)).clamp(
            0,
            1,
          );
      points.add(Offset(x, y));
    }

    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        final distance = (points[i] - points[j]).distance;
        if (distance < 180) {
          paint.color = const Color(
            0xFF3B82F6,
          ).withOpacity((1 - distance / 180) * 0.15);
          canvas.drawLine(points[i], points[j], paint);
        }
      }
    }

    for (var point in points) {
      final dotPaint =
          Paint()..color = const Color(0xFF60A5FA).withOpacity(0.2);
      canvas.drawCircle(point, 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(NeuralBackgroundPainter oldDelegate) => true;
}
