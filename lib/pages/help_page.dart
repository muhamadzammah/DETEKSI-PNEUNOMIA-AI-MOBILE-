import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const Color bgColor = Color(0xFF101922);
  static const Color cardColor = Color(0xFF162033);
  static const Color accentColor = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Panduan AI Medis',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(
              icon: Icons.smart_toy_outlined,
              title: 'Tentang AI Deteksi Penyakit',
            ),
            _infoCard(
              icon: Icons.health_and_safety_outlined,
              content:
                  'Aplikasi ini menggunakan kecerdasan buatan (AI) untuk membantu '
                  'mendeteksi indikasi penyakit pneumonia dari citra medis '
                  '(seperti X-ray paru-paru). Hasil yang ditampilkan bersifat '
                  'pendukung dan tidak menggantikan diagnosis dokter.',
            ),

            const SizedBox(height: 25),

            _sectionTitle(
              icon: Icons.camera_alt_outlined,
              title: 'Cara Menggunakan Deteksi AI',
            ),
            _stepCard(
              step: '1',
              title: 'Unggah Citra Medis',
              description:
                  'Masuk ke menu Deteksi Pneumonia, lalu unggah gambar X-ray '
                  'paru-paru dengan format JPG atau PNG.',
            ),
            _stepCard(
              step: '2',
              title: 'Proses Analisis AI',
              description:
                  'Sistem AI akan menganalisis citra menggunakan model deep learning '
                  'dan mengekstrak pola yang berkaitan dengan pneumonia.',
            ),
            _stepCard(
              step: '3',
              title: 'Lihat Hasil & Rekomendasi',
              description:
                  'Hasil deteksi akan ditampilkan beserta tingkat keyakinan '
                  'dan rekomendasi medis awal.',
            ),

            const SizedBox(height: 25),

            _sectionTitle(
              icon: Icons.analytics_outlined,
              title: 'Memahami Hasil Deteksi',
            ),
            _infoCard(
              icon: Icons.info_outline,
              content:
                  'Hasil AI terdiri dari kategori (Normal / Pneumonia), '
                  'persentase keyakinan, dan rekomendasi. '
                  'Semakin tinggi persentase, semakin kuat indikasi berdasarkan model.',
            ),

            const SizedBox(height: 25),

            _sectionTitle(
              icon: Icons.warning_amber_rounded,
              title: 'Penting untuk Diperhatikan',
            ),
            _infoCard(
              icon: Icons.local_hospital_outlined,
              content:
                  'Aplikasi ini bukan alat diagnosis resmi. '
                  'Jika hasil AI menunjukkan indikasi pneumonia, '
                  'segera konsultasikan ke dokter atau fasilitas kesehatan terdekat.',
            ),

            const SizedBox(height: 30),

            _contactCard(),
          ],
        ),
      ),
    );
  }

  // ===================== WIDGET KOMPONEN =====================

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: accentColor, size: 26),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _infoCard({required IconData icon, required String content}) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              content,
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepCard({
    required String step,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: accentColor,
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            '📩 Bantuan & Dukungan',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Jika Anda mengalami kendala atau memiliki pertanyaan '
            'terkait penggunaan AI deteksi penyakit, silakan hubungi:',
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 10),
          Text(
            'Email: support@ai-medis.app',
            style: TextStyle(color: Colors.white),
          ),
          SizedBox(height: 4),
          Text(
            'Jam Layanan: 08.00 – 17.00 WIB',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
