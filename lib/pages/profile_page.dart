import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/profile_model.dart';
import '../services/profile_service.dart';

/// AI DARK THEME
const Color bgDark = Color(0xFF101922);
const Color cardDark = Color(0xFF151F2E);
const Color neonBlue = Color(0xFF3A86FF);
const Color neonCyan = Color(0xFF4CC9F0);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();

  final _nameController = TextEditingController();
  final _umurController = TextEditingController();
  final _beratController = TextEditingController();
  final _tinggiController = TextEditingController();

  String? _avatarUrl;
  bool _loading = true;
  Profile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _profileService.supabase.auth.currentUser;
    if (user == null) return;

    final data = await _profileService.getProfile(user.id);

    if (data != null) {
      setState(() {
        _profile = data;
        _nameController.text = data.fullName ?? '';
        _umurController.text = data.umur?.toString() ?? '';
        _beratController.text = data.beratBadan?.toString() ?? '';
        _tinggiController.text = data.tinggiBadan?.toString() ?? '';
        _avatarUrl = data.avatarUrl;
        _loading = false;
      });
    } else {
      final newProfile = Profile(id: user.id, email: user.email ?? '');
      await _profileService.saveProfile(newProfile);
      setState(() {
        _profile = newProfile;
        _loading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_profile == null) return;

    final updated = Profile(
      id: _profile!.id,
      email: _profile!.email,
      fullName: _nameController.text.trim(),
      umur: int.tryParse(_umurController.text),
      beratBadan: int.tryParse(_beratController.text),
      tinggiBadan: int.tryParse(_tinggiController.text),
      avatarUrl: _avatarUrl,
    );

    await _profileService.saveProfile(updated);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui')));
  }

  Future<void> _uploadAvatar() async {
    final user = _profileService.supabase.auth.currentUser;
    if (user == null) return;

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    final file = File(picked.path);
    setState(() => _avatarUrl = file.path);

    final url = await _profileService.uploadAvatar(file, user.id);
    if (url != null) {
      setState(() => _avatarUrl = url);
      await _saveProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: bgDark,
        body: Center(child: CircularProgressIndicator(color: neonCyan)),
      );
    }

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        title: const Text("Profil Pengguna"),
        centerTitle: true,
        backgroundColor: cardDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            GestureDetector(
              onTap: _uploadAvatar,
              child: CircleAvatar(
                radius: 55,
                backgroundColor: neonBlue.withOpacity(0.2),
                backgroundImage: _avatarUrl == null
                    ? null
                    : (_avatarUrl!.startsWith('http')
                          ? NetworkImage(_avatarUrl!)
                          : FileImage(File(_avatarUrl!)) as ImageProvider),
                child: _avatarUrl == null
                    ? const Icon(Icons.camera_alt, size: 36, color: neonBlue)
                    : null,
              ),
            ),

            const SizedBox(height: 26),

            _input("Nama Lengkap", _nameController),
            _input("Umur (tahun)", _umurController, number: true),
            _input("Berat Badan (kg)", _beratController, number: true),
            _input("Tinggi Badan (cm)", _tinggiController, number: true),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save),
                label: const Text("Simpan Profil"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: neonBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController controller, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: cardDark,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
