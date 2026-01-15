import 'package:flutter/material.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static const Color bgColor = Color(0xFF101922);
  static const Color cardColor = Color(0xFF162033);
  static const Color accentColor = Color(0xFF4FC3F7);

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Apa itu Pneumonia?',
      'message':
          'Pneumonia adalah infeksi yang menyebabkan peradangan pada kantung udara di paru-paru. '
          'AI dalam aplikasi ini membantu mendeteksi pola awal dari citra X-ray.',
      'time': 'Baru saja',
      'icon': Icons.info_outline,
    },
    {
      'title': 'Cara Membaca Hasil Deteksi AI',
      'message':
          'Hasil AI menampilkan kategori dan tingkat keyakinan. '
          'Persentase tinggi menunjukkan indikasi kuat berdasarkan model, '
          'namun tetap perlu konfirmasi dokter.',
      'time': '10 menit lalu',
      'icon': Icons.analytics_outlined,
    },
    {
      'title': 'Tips Menjaga Kesehatan Paru-paru',
      'message':
          'Hindari asap rokok, gunakan masker di lingkungan berpolusi, '
          'dan segera periksa jika mengalami batuk berkepanjangan.',
      'time': '1 jam lalu',
      'icon': Icons.favorite_border,
    },
    {
      'title': 'Peringatan Medis',
      'message':
          'Jika AI mendeteksi indikasi pneumonia, segera konsultasikan '
          'hasilnya ke tenaga medis profesional.',
      'time': 'Kemarin',
      'icon': Icons.warning_amber_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Edukasi & Informasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: Colors.white,
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text(
                'Belum ada informasi 📭',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _buildNotificationCard(
                  notif['title'],
                  notif['message'],
                  notif['time'],
                  notif['icon'],
                );
              },
            ),
    );
  }

  Widget _buildNotificationCard(
    String title,
    String message,
    String time,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: accentColor.withOpacity(0.15),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white70, height: 1.45),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(fontSize: 12, color: Colors.white38),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white38),
            onPressed: () {
              _showNotificationOptions(context, title);
            },
          ),
        ],
      ),
    );
  }

  void _showNotificationOptions(BuildContext context, String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  'Hapus Informasi',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Informasi dihapus')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
