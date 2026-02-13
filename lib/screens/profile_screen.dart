import 'dart:io';
import 'dart:ui';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';
import 'fines_page.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _webImagePath;
  File? _mobileImage;

  // State untuk denda
  double _totalDenda = 0;
  bool _isLoadingDenda = true;

  late TextEditingController _emailController;
  late TextEditingController _countryController;
  late TextEditingController _institutionController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _countryController = TextEditingController();
    _institutionController = TextEditingController();
    _loadProfileImage();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchTotalDenda();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _countryController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  // LOGIC AREA - TIDAK DISENTUH
  Future<void> _fetchTotalDenda() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final String userId = auth.user?.id.toString() ?? '';

    if (userId.isEmpty || userId == '0') {
      setState(() => _isLoadingDenda = false);
      return;
    }

    final apiUrl = 'http://192.168.100.26:8000/api/fines?user_id=$userId';

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List data = decoded['data'] ?? [];

        double tempTotal = 0;
        for (var item in data) {
          var amountRaw = item['amount'];
          double amountValue = double.tryParse(amountRaw.toString()) ?? 0.0;
          tempTotal += amountValue;
        }

        setState(() {
          _totalDenda = tempTotal;
          _isLoadingDenda = false;
        });
      } else {
        setState(() => _isLoadingDenda = false);
      }
    } catch (e) {
      debugPrint('Error fetching denda for profile: $e');
      setState(() => _isLoadingDenda = false);
    }
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');
    if (path != null) {
      if (kIsWeb) {
        setState(() => _webImagePath = path);
      } else {
        final file = File(path);
        if (await file.exists()) {
          setState(() => _mobileImage = file);
        }
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', image.path);

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
      );

      bool success = false;
      try {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          success = await auth.uploadProfilePhoto(bytes);
        } else {
          success = await auth.uploadProfilePhoto(File(image.path));
        }
      } catch (e) {
        debugPrint("--- LOG ERROR: $e ---");
      }

      if (!mounted) return;
      Navigator.pop(context);

      if (success) {
        setState(() {
          if (kIsWeb) {
            _webImagePath = image.path;
          } else {
            _mobileImage = File(image.path);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diunggah!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showEditDialog(
    String currentEmail,
    String currentCountry,
    String currentInstitution,
  ) {
    _emailController.text = currentEmail;
    _countryController.text = currentCountry;
    _institutionController.text = currentInstitution;

    showDialog(
      context: context,
      builder:
          (context) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              title: Text(
                'Perbarui Profil',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0D47A1),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(
                    _emailController,
                    'Alamat Surel',
                    Icons.mail_outline,
                  ),
                  _buildTextField(
                    _countryController,
                    'Identitas Bangsa',
                    Icons.public,
                  ),
                  _buildTextField(
                    _institutionController,
                    'Lembaga Akademik',
                    Icons.school_outlined,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Simpan',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF0D47A1)),
          filled: true,
          fillColor: Colors.blue.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return 'Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    final String userId = user?.id.toString() ?? '0';
    final String email =
        _emailController.text.isNotEmpty
            ? _emailController.text
            : (user?.email ?? 'user@iwu.ac.id');
    final String name =
        (user?.name != null && user!.name.trim().isNotEmpty)
            ? user.name
            : 'Anggota Terhormat';
    final String country =
        _countryController.text.isNotEmpty
            ? _countryController.text
            : 'Indonesia';
    final String institution =
        _institutionController.text.isNotEmpty
            ? _institutionController.text
            : 'IWU';

    ImageProvider? profileImage;
    String? photoUrl = user?.profilePhoto;

    if (photoUrl != null && photoUrl.startsWith('http')) {
      if (photoUrl.contains('/storage/profiles/')) {
        String filename = photoUrl.split('/').last;
        profileImage = NetworkImage(
          "http://192.168.100.26:8000/api/profile-photo/$filename",
        );
      } else {
        profileImage = NetworkImage(photoUrl);
      }
    } else if (kIsWeb && _webImagePath != null) {
      profileImage = NetworkImage(_webImagePath!);
    } else if (!kIsWeb && _mobileImage != null) {
      profileImage = FileImage(_mobileImage!);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // HEADER DENGAN BACKGROUND LENGKUNG BIRU
            Stack(
              children: [
                ClipPath(
                  clipper: HeaderClipper(),
                  child: Container(
                    height: 320,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0D47A1),
                          Color(0xFF1976D2),
                          Color(0xFF42A5F5),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        FadeInDown(
                          child: Text(
                            'AKUN SAYA',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 3,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        // FOTO PROFIL DENGAN RING LUXURY
                        FadeInDown(
                          duration: const Duration(milliseconds: 800),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 65,
                                  backgroundColor: Colors.white,
                                  backgroundImage: profileImage,
                                  child:
                                      profileImage == null
                                          ? const Icon(
                                            Icons.person,
                                            size: 70,
                                            color: Colors.grey,
                                          )
                                          : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: Color(0xFF0D47A1),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        FadeInUp(
                          child: Column(
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                email,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // SUB-JUDUL CARD
                  FadeInLeft(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 10),
                      child: Text(
                        "INFORMASI AKADEMIK",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  // CARD INFORMASI
                  _buildProfileCard([
                    _buildInfoTile(Icons.public, 'Negara', country),
                    _buildInfoTile(Icons.school, 'Institusi', institution),
                    _buildInfoTile(
                      Icons.verified_user,
                      'Status Akun',
                      (user?.isActive ?? false) ? 'Aktif' : 'Menunggu',
                    ),
                    _buildInfoTile(
                      Icons.monetization_on,
                      'Total Denda',
                      _isLoadingDenda ? '...' : _formatCurrency(_totalDenda),
                    ),
                  ]),

                  const SizedBox(height: 30),
                  FadeInLeft(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 10),
                      child: Text(
                        "PENGATURAN & LAYANAN",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),

                  _buildActionButton(
                    label: 'Perbarui Data Profil',
                    icon: Icons.edit_note_rounded,
                    color: const Color(0xFF1976D2),
                    onTap: () => _showEditDialog(email, country, institution),
                  ),
                  const SizedBox(height: 12),
                  _buildActionButton(
                    label: 'Rincian Denda Saya',
                    icon: Icons.receipt_long_rounded,
                    color: Colors.orange[800]!,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FinesPage(userId: userId),
                        ),
                      );
                      _fetchTotalDenda();
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionButton(
                    label: 'Keluar dari Aplikasi',
                    icon: Icons.logout_rounded,
                    color: Colors.redAccent,
                    onTap: () {
                      auth.logout();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(List<Widget> children) {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: Colors.blue.withOpacity(0.1)),
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF0D47A1), size: 18),
          ),
          const SizedBox(width: 15),
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return FadeInUp(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.2)),
              color: color.withOpacity(0.05),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 15),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: color.withOpacity(0.3),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// CLIPPER UNTUK HEADER MELENGKUNG - DIPERBAIKI
class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 60,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
