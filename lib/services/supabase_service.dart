// lib/services/supabase_service.dart
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;

  // ─── AUTH ────────────────────────────────────────────────

  static Future<AuthResponse> login(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
    String? nim,
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'nim': nim},
    );
    if (res.user != null) {
      await _client.from('profiles').upsert({
        'id': res.user!.id,
        'full_name': fullName,
        'email': email,
        'nim': nim,
        'role': 'mahasiswa',
      });
    }
    return res;
  }

  static Future<void> logout() async {
    await _client.auth.signOut();
  }

  static User? get currentUser => _client.auth.currentUser;

  // ─── PROFILE ─────────────────────────────────────────────

  static Future<Profile?> getProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return Profile.fromJson(data);
  }

  // ─── CATEGORIES ──────────────────────────────────────────

  static Future<List<Category>> getCategories() async {
    final data = await _client
        .from('categories')
        .select()
        .order('name');
    return (data as List).map((c) => Category.fromJson(c)).toList();
  }

  // ─── REPORTS ─────────────────────────────────────────────

  static Future<List<Report>> getMyReports(String userId) async {
    final data = await _client
        .from('reports')
        .select('*, categories(*), report_photos(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((r) => Report.fromJson(r)).toList();
  }

  static Future<Report?> getReportDetail(String reportId) async {
    final data = await _client
        .from('reports')
        .select('*, categories(*), report_photos(*)')
        .eq('id', reportId)
        .single();
    return Report.fromJson(data);
  }

  static Future<Report> createReport({
    required String categoryId,
    required String title,
    required String description,
    required String locationName,
    double? latitude,
    double? longitude,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final data = await _client.from('reports').insert({
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'status': 'pending',
    }).select('*, categories(*), report_photos(*)').single();
    return Report.fromJson(data);
  }

  // ─── PHOTOS ──────────────────────────────────────────────

  static Future<void> uploadPhoto({
    required String reportId,
    required File imageFile,
  }) async {
    final ext = imageFile.path.split('.').last;
    final filename = '$reportId/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage
        .from('foto-laporan')
        .upload(filename, imageFile);

    final publicUrl = _client.storage
        .from('foto-laporan')
        .getPublicUrl(filename);

    await _client.from('report_photos').insert({
      'report_id': reportId,
      'photo_url': publicUrl,
    });
  }
}
