import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/profile_page.dart';
import 'services/profile_service.dart';
import 'models/profile_model.dart';
import 'dart:io';
import 'pages/settings_page.dart';
import 'pages/help_page.dart';
import 'pages/notification_page.dart';
import 'pages/pneunomia.dart';
import 'pages/riwayat_deteksi.dart';
import 'pages/register_page.dart';

// ===== AI DARK THEME COLORS =====
// ===== AI DARK THEME COLORS =====
const Color neonRed = Color(0xFFFF4D6D);
const Color bgDark = Color(0xFF101922); // background utama
const Color cardDark = Color(0xFF151F2E); // card / panel
const Color neonBlue = Color(0xFF3A86FF);
const Color neonCyan = Color(0xFF4CC9F0);
const Color neonGreen = Color(0xFF2EC4B6);
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lnljotuxldxuudlifwfb.supabase.co',

    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxubGpvdHV4bGR4dXVkbGlmd2ZiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NDcxOTEsImV4cCI6MjA3NjEyMzE5MX0.XvWbM-7ziC_mixqQXcPex85dRdExZtwPhaeOvSyc6j0',
  );

  runApp(const PneumoniaApp());
}

class PneumoniaApp extends StatelessWidget {
  const PneumoniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Pneumonia Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

/// ===============================
///  CEK LOGIN
/// ===============================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    return session != null ? const HomePage() : const LoginPage();
  }
}

/// ===============================
///  LOGIN PAGE
/// ===============================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final supabase = Supabase.instance.client;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscure = true;

  Future<void> _login() async {
    setState(() => isLoading = true);

    try {
      final res = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (res.session != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.redAccent, content: Text(e.message)),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// 🔹 AI LOGO
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [neonBlue, neonCyan]),
                  boxShadow: const [
                    BoxShadow(color: Colors.black45, blurRadius: 20),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_heart,
                  size: 54,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 TITLE
              const Text(
                'AI Pneumonia Detection',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Masuk untuk mulai analisis X-Ray dengan AI',
                style: TextStyle(color: Colors.white54),
              ),

              const SizedBox(height: 36),

              /// 🔹 LOGIN CARD
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: cardDark,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Colors.black45, blurRadius: 20),
                  ],
                ),
                child: Column(
                  children: [
                    /// EMAIL
                    TextField(
                      controller: emailController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Icons.email, color: neonBlue),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    /// PASSWORD
                    TextField(
                      controller: passwordController,
                      obscureText: obscure,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Icons.lock, color: neonBlue),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure ? Icons.visibility_off : Icons.visibility,
                            color: Colors.white54,
                          ),
                          onPressed: () {
                            setState(() => obscure = !obscure);
                          },
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    /// 🔹 LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: neonBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              /// 🔹 REGISTER
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  );
                },
                child: const Text(
                  'Belum punya akun? Daftar',
                  style: TextStyle(
                    color: neonCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ===============================
///  HOME PAGE
/// ===============================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  final supabase = Supabase.instance.client;

  final List<Widget> pages = const [
    DashboardPage(),
    NotificationPage(), // halaman edukasi
    SettingsPage(),
  ];

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: pages[selectedIndex],

      /// 🔹 AI DARK BOTTOM NAV (FIX LABEL TIDAK KELIHATAN)
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>((
            states,
          ) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(
                color: Colors.white, // ✅ TERLIHAT SAAT AKTIF
                fontWeight: FontWeight.w600,
                fontSize: 12,
              );
            }
            return const TextStyle(
              color: Colors.white54, // ✅ TERLIHAT SAAT TIDAK AKTIF
              fontSize: 12,
            );
          }),
        ),
        child: NavigationBar(
          height: 70,
          backgroundColor: cardDark,
          selectedIndex: selectedIndex,
          indicatorColor: neonBlue.withOpacity(0.18),

          onDestinationSelected: (index) {
            if (index == 2) {
              _logout();
            } else {
              setState(() => selectedIndex = index);
            }
          },

          destinations: [
            /// 🔹 BERANDA
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color: selectedIndex == 0 ? neonBlue : Colors.white54,
              ),
              selectedIcon: const Icon(Icons.home, color: neonBlue),
              label: 'Beranda',
            ),

            /// 🔹 EDUKASI (ICON EDUKASI BENERAN)
            NavigationDestination(
              icon: Icon(
                Icons.psychology_outlined,
                color: selectedIndex == 1 ? neonCyan : Colors.white54,
              ),
              selectedIcon: const Icon(Icons.psychology, color: neonCyan),
              label: 'Edukasi',
            ),

            /// 🔹 KELUAR
            NavigationDestination(
              icon: Icon(
                Icons.logout,
                color: selectedIndex == 2 ? neonRed : Colors.white54,
              ),
              label: 'Keluar',
            ),
          ],
        ),
      ),
    );
  }
}

/// ===============================
///  DASHBOARD PAGE (PUNYAMU)
/// ===============================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ProfileService _profileService = ProfileService();
  Profile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final data = await _profileService.getProfile(user.id);
    setState(() {
      _profile = data;
      _loading = false;
    });
  }

  String greetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    if (hour < 19) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: neonBlue))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔹 AI HEADER
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF151F2E), Color(0xFF1C2740)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greetingMessage(),
                                  style: const TextStyle(color: Colors.white54),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _profile?.fullName ?? 'Pengguna',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'AI Pneumonia Detection System',
                                  style: TextStyle(
                                    color: Colors.white38,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.biotech, color: neonCyan, size: 46),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    /// 🔹 AI STATUS
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardDark,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 18),
                        ],
                      ),
                      child: Row(
                        children: const [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Color(0xFF1C2740),
                            child: Icon(
                              Icons.monitor_heart,
                              color: neonBlue,
                              size: 30,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Sistem AI aktif dan siap menganalisis pneumonia berbasis citra X-Ray',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// 🔹 STAT BAR
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: cardDark,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _statItem(Icons.history, '23', 'Riwayat'),
                          _statItem(Icons.verified, 'Normal', 'Status'),
                          _statItem(Icons.analytics, '95%', 'Akurasi'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 34),

                    /// 🔹 MENU AI
                    const Text(
                      'AI Diagnostic Actions',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _aiMenu(
                      icon: Icons.monitor_heart,
                      title: 'Deteksi Pneumonia',
                      subtitle: 'Analisis X-Ray dengan AI',
                      color: Colors.redAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PneumoniaPage(),
                          ),
                        );
                      },
                    ),

                    _aiMenu(
                      icon: Icons.history,
                      title: 'Riwayat Deteksi',
                      subtitle: 'Hasil diagnosis sebelumnya',
                      color: Colors.deepPurpleAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RiwayatDeteksiPage(),
                          ),
                        );
                      },
                    ),

                    _aiMenu(
                      icon: Icons.person,
                      title: 'Profil Pasien',
                      subtitle: 'Informasi akun pengguna',
                      color: neonBlue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfilePage(),
                          ),
                        );
                      },
                    ),

                    _aiMenu(
                      icon: Icons.help_outline,
                      title: 'Panduan Sistem',
                      subtitle: 'Cara penggunaan AI',
                      color: neonGreen,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HelpPage()),
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  /// 🔹 STAT ITEM
  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: neonCyan, size: 26),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ],
    );
  }

  /// 🔹 MENU TILE AI
  Widget _aiMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardDark,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 16)],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white30,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
