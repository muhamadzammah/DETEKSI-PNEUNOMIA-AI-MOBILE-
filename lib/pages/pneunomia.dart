import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

/// ===== AI DARK THEME COLORS =====
const Color bgDark = Color(0xFF101922);
const Color cardDark = Color(0xFF151F2E);
const Color neonBlue = Color(0xFF3A86FF);
const Color neonCyan = Color(0xFF4CC9F0);
const Color neonGreen = Color(0xFF2EC4B6);
const Color neonRed = Color(0xFFFF4D6D);

class PneumoniaPage extends StatefulWidget {
  const PneumoniaPage({super.key});

  @override
  State<PneumoniaPage> createState() => _PneumoniaPageState();
}

class _PneumoniaPageState extends State<PneumoniaPage> {
  File? _image;
  bool _loading = false;
  Map<String, dynamic>? _result;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        _result = null;
      });
    }
  }

  Future<void> _uploadAndPredict() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan pilih gambar X-Ray terlebih dahulu"),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.0.2.2:5001/predict'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('file', _image!.path),
      );

      var response = await request.send();
      var resBody = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        setState(() {
          _result = jsonDecode(resBody.body);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memproses (${response.statusCode})")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Kesalahan koneksi: $e")));
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        title: const Text("AI Pneumonia Detection"),
        backgroundColor: cardDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            const Text(
              "Unggah X-Ray Dada",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Sistem AI akan menganalisis citra X-Ray untuk mendeteksi pneumonia.",
              style: TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 24),

            /// 🔹 IMAGE PREVIEW
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 16),
                ],
              ),
              child: _image == null
                  ? const Center(
                      child: Text(
                        "Belum ada gambar X-Ray",
                        style: TextStyle(color: Colors.white38),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    ),
            ),

            const SizedBox(height: 24),

            /// 🔹 PICK IMAGE BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _iconButton(
                  icon: Icons.photo_library,
                  label: "Galeri",
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                _iconButton(
                  icon: Icons.camera_alt,
                  label: "Kamera",
                  onTap: () => _pickImage(ImageSource.camera),
                ),
              ],
            ),

            const SizedBox(height: 26),

            /// 🔹 DETECT BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _uploadAndPredict,
                icon: const Icon(Icons.biotech),
                label: const Text(
                  "Mulai Deteksi AI",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: neonBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (_loading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: neonCyan),
                    SizedBox(height: 12),
                    Text(
                      "AI sedang menganalisis...",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),

            if (_result != null && !_loading) _buildResultCard(_result!),
          ],
        ),
      ),
    );
  }

  /// 🔹 RESULT CARD
  Widget _buildResultCard(Map<String, dynamic> result) {
    final diagnosis = result['label']?.toString() ?? '-';
    final severity = result['severity']?.toString() ?? '-';
    final confidence = (result['confidence'] ?? 0.0).toDouble();
    final recommendations = (result['recommendations'] is List)
        ? result['recommendations'] as List
        : [];

    final Color diagnosisColor = diagnosis.toLowerCase().contains("pneumonia")
        ? neonRed
        : neonGreen;

    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 18)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Hasil Analisis AI",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Divider(color: Colors.white24),

          _resultRow("Diagnosis", diagnosis, diagnosisColor),
          _resultRow("Keparahan", severity, neonCyan),

          const SizedBox(height: 18),

          /// 🔹 CONFIDENCE
          Row(
            children: [
              SizedBox(
                height: 60,
                width: 60,
                child: CircularProgressIndicator(
                  value: confidence.clamp(0.0, 1.0),
                  strokeWidth: 6,
                  backgroundColor: Colors.white12,
                  color: confidence >= 0.8
                      ? neonGreen
                      : confidence >= 0.6
                      ? Colors.orange
                      : neonRed,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                "Akurasi ${(confidence * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          /// 🔹 REKOMENDASI MEDIS (AMAN & CONDITIONAL)
          if (recommendations.isNotEmpty) ...[
            const SizedBox(height: 26),

            const Text(
              "💡 Rekomendasi Medis",
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ...recommendations.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, color: neonCyan, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        r.toString(),
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 ICON BUTTON
  Widget _iconButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: cardDark,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 14)],
          ),
          child: Column(
            children: [
              Icon(icon, color: neonBlue, size: 30),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
