import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// ===== AI DARK THEME =====
const Color bgDark = Color(0xFF101922);
const Color cardDark = Color(0xFF151F2E);
const Color neonBlue = Color(0xFF3A86FF);
const Color neonCyan = Color(0xFF4CC9F0);
const Color neonGreen = Color(0xFF2EC4B6);
const Color neonRed = Color(0xFFFF4D6D);

void main() {
  runApp(const RiwayatDeteksiApp());
}

class RiwayatDeteksiApp extends StatelessWidget {
  const RiwayatDeteksiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Riwayat Deteksi',
      theme: ThemeData.dark(useMaterial3: true),
      home: const RiwayatDeteksiPage(),
    );
  }
}

class RiwayatDeteksiPage extends StatefulWidget {
  const RiwayatDeteksiPage({super.key});

  @override
  State<RiwayatDeteksiPage> createState() => _RiwayatDeteksiPageState();
}

class _RiwayatDeteksiPageState extends State<RiwayatDeteksiPage> {
  List<dynamic> dataPasien = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchDataPasien();
  }

  Future<void> fetchDataPasien() async {
    const apiUrl = 'http://10.0.2.2:5001/api/pasien';
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          dataPasien = json.decode(response.body);
          loading = false;
        });
      }
    } catch (_) {
      setState(() => loading = false);
    }
  }

  Color severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'normal':
        return neonGreen;
      case 'sedang':
        return Colors.orange;
      case 'berat':
        return neonRed;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        title: const Text("Riwayat Deteksi AI"),
        centerTitle: true,
        backgroundColor: cardDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: neonCyan))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dataPasien.length,
              itemBuilder: (context, index) {
                final p = dataPasien[index];
                return _buildPatientCard(p);
              },
            ),
    );
  }

  /// 🔹 PATIENT CARD
  Widget _buildPatientCard(dynamic p) {
    final String imageUrl = 'http://10.0.2.2:5001/${p['file_path']}';
    final double confidence = (p['confidence'] ?? 0.0).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 16)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 IMAGE
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (_) => Dialog(
                backgroundColor: Colors.black,
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                imageUrl,
                width: 95,
                height: 95,
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(width: 14),

          /// 🔹 DATA
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p['nama'] ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),
                Text(
                  "Umur: ${p['umur']} • ${p['jenis_kelamin']}",
                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 4),
                Text(
                  p['alamat'] ?? '-',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),

                const SizedBox(height: 10),

                /// 🔹 BADGES
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _badge(p['predicted_label'] ?? '-', neonBlue),
                    _badge(
                      p['severity'] ?? '-',
                      severityColor(p['severity'] ?? ''),
                    ),
                    _badge(
                      "${(confidence * 100).toStringAsFixed(1)}%",
                      neonCyan,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 BADGE
  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
