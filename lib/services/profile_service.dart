import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;
import '../models/profile_model.dart';

class ProfileService {
  final supabase = Supabase.instance.client;

  /// Ambil data profil user dari Supabase
  Future<Profile?> getProfile(String userId) async {
    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromMap(data);
  }

  /// Simpan atau update profil user
  Future<void> saveProfile(Profile profile) async {
    await supabase.from('profiles').upsert(profile.toMap());
  }

  Future<String?> uploadAvatar(File file, String userId) async {
    try {
      final fileExt = path.extension(file.path);
      final fileName =
          '${userId}_${DateTime.now().millisecondsSinceEpoch}$fileExt';
      final filePath = fileName;

      // 🔹 upload ke bucket 'avatars'
      await supabase.storage.from('avatars').upload(filePath, file);

      // 🔹 ambil URL publik
      final publicUrl = supabase.storage.from('avatars').getPublicUrl(filePath);

      // 🔹 update avatar_url di tabel profiles
      await supabase
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', userId);

      print('✅ Avatar uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('❌ Error upload avatar: $e');
      return null;
    }
  }
}
