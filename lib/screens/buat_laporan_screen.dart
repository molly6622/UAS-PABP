// lib/screens/buat_laporan_screen.dart
// Platform-specific features: KAMERA (image_picker) + GPS (geolocator)
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/supabase_service.dart';
import '../services/location_service.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class BuatLaporanScreen extends StatefulWidget {
  const BuatLaporanScreen({super.key});

  @override
  State<BuatLaporanScreen> createState() => _BuatLaporanScreenState();
}

class _BuatLaporanScreenState extends State<BuatLaporanScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  List<Category> _categories = [];
  String? _selectedCategoryId;
  List<File> _photos = [];           // Platform-specific: foto dari kamera/galeri
  double? _latitude;                  // Platform-specific: koordinat GPS
  double? _longitude;
  bool _loadingLocation = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await SupabaseService.getCategories();
    if (mounted) setState(() => _categories = cats);
  }

  // ── PLATFORM-SPECIFIC: Ambil foto dari kamera ──────────────
  Future<void> _pickFromCamera() async {
    if (_photos.length >= 3) {
      _showSnack('Maksimal 3 foto.');
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,    // Buka kamera native
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (picked != null && mounted) {
      setState(() => _photos.add(File(picked.path)));
    }
  }

  // ── PLATFORM-SPECIFIC: Ambil foto dari galeri ──────────────
  Future<void> _pickFromGallery() async {
    if (_photos.length >= 3) {
      _showSnack('Maksimal 3 foto.');
      return;
    }
    final picker = ImagePicker();
    final remaining = 3 - _photos.length;
    final picked = await picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (picked.isNotEmpty && mounted) {
      final toAdd = picked.take(remaining).map((x) => File(x.path)).toList();
      setState(() => _photos.addAll(toAdd));
    }
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  // ── PLATFORM-SPECIFIC: Deteksi lokasi via GPS ──────────────
  Future<void> _detectLocation() async {
    setState(() { _loadingLocation = true; _error = null; });
    try {
      final result = await LocationService.getCurrentLocation();
      if (result != null && mounted) {
        setState(() {
          _latitude = result.latitude;
          _longitude = result.longitude;
          _locationCtrl.text = result.address;
        });
        _showSnack('✅ Lokasi berhasil dideteksi!');
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (_selectedCategoryId == null) {
      setState(() => _error = 'Pilih kategori kerusakan terlebih dahulu.');
      return;
    }
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Judul laporan wajib diisi.');
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Deskripsi wajib diisi.');
      return;
    }
    if (_locationCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Lokasi wajib diisi.');
      return;
    }

    setState(() { _submitting = true; _error = null; });
    try {
      // Buat laporan ke Supabase
      final report = await SupabaseService.createReport(
        categoryId: _selectedCategoryId!,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        locationName: _locationCtrl.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
      );

      // Upload foto (kalau ada)
      for (final photo in _photos) {
        await SupabaseService.uploadPhoto(
          reportId: report.id,
          imageFile: photo,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Laporan berhasil dikirim!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _error = 'Gagal mengirim laporan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tambah Foto',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(0xFF111827))),
              const SizedBox(height: 16),
              // Ambil dari kamera (platform-specific)
              ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(primaryColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      color: Color(primaryColor), size: 22),
                ),
                title: const Text('Kamera',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Foto langsung kerusakan'),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromCamera();
                },
              ),
              ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_rounded,
                      color: Color(0xFF10B981), size: 22),
                ),
                title: const Text('Galeri',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Pilih dari foto tersimpan'),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFF374151), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Buat Laporan Baru',
          style: TextStyle(
              color: Color(0xFF111827),
              fontWeight: FontWeight.w700,
              fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Error
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  children: [
                    const Text('⚠️'),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(_error!,
                            style: const TextStyle(
                                color: Color(0xFFDC2626), fontSize: 13))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── SECTION 1: Kategori ───────────────────────────
            _buildCard(
              title: '🏷️ Kategori Kerusakan',
              child: _categories.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(primaryColor)))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((cat) {
                        final selected = _selectedCategoryId == cat.id;
                        return GestureDetector(
                          onTap: () => setState(
                              () => _selectedCategoryId = cat.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(primaryColor)
                                      .withOpacity(0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? const Color(primaryColor)
                                    : const Color(0xFFE5E7EB),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(cat.icon,
                                    style:
                                        const TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? const Color(primaryColor)
                                        : const Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 12),

            // ── SECTION 2: Detail ─────────────────────────────
            _buildCard(
              title: '📝 Detail Laporan',
              child: Column(
                children: [
                  _buildInputLabel('Judul Laporan'),
                  const SizedBox(height: 6),
                  _buildInput(
                    controller: _titleCtrl,
                    hint: 'Contoh: AC Gedung A Lantai 3 Tidak Dingin',
                  ),
                  const SizedBox(height: 14),
                  _buildInputLabel('Deskripsi Kerusakan'),
                  const SizedBox(height: 6),
                  _buildInput(
                    controller: _descCtrl,
                    hint: 'Jelaskan detail kerusakan yang kamu temukan...',
                    maxLines: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── SECTION 3: LOKASI (GPS) ───────────────────────
            _buildCard(
              title: '📍 Lokasi Kerusakan',
              subtitle: 'Tap GPS untuk deteksi otomatis',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _locationCtrl,
                          decoration: InputDecoration(
                            hintText:
                                'Contoh: Gedung A Lantai 3 Ruang 301',
                            hintStyle: const TextStyle(
                                color: Color(0xFFD1D5DB), fontSize: 13),
                            filled: true,
                            fillColor: const Color(0xFFF9FAFB),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: Color(0xFFE5E7EB))),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: Color(0xFFE5E7EB))),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: Color(primaryColor),
                                    width: 1.5)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Tombol GPS (platform-specific feature)
                      GestureDetector(
                        onTap: _loadingLocation ? null : _detectLocation,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _latitude != null
                                ? const Color(0xFF10B981)
                                : const Color(primaryColor),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _loadingLocation
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _latitude != null
                                      ? Icons.location_on_rounded
                                      : Icons.gps_fixed_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                        ),
                      ),
                    ],
                  ),
                  if (_latitude != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: Color(0xFF10B981), size: 14),
                          const SizedBox(width: 6),
                          Text(
                            'GPS: ${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF059669),
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── SECTION 4: FOTO (Kamera) ──────────────────────
            _buildCard(
              title: '📷 Foto Kerusakan',
              subtitle: 'Maksimal 3 foto',
              child: Column(
                children: [
                  // Preview foto yang sudah dipilih
                  if (_photos.isNotEmpty) ...[
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _photos.length,
                        itemBuilder: (_, i) => Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: FileImage(_photos[i]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 12,
                              child: GestureDetector(
                                onTap: () => _removePhoto(i),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close_rounded,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Tombol tambah foto
                  if (_photos.length < 3)
                    GestureDetector(
                      onTap: _showPhotoOptions,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: const [
                            Icon(Icons.add_a_photo_outlined,
                                color: Color(0xFF9CA3AF), size: 28),
                            SizedBox(height: 8),
                            Text(
                              'Tambah Foto Kerusakan',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6B7280),
                                  fontSize: 13),
                            ),
                            Text(
                              'Kamera atau Galeri',
                              style: TextStyle(
                                  color: Color(0xFF9CA3AF), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            PrimaryButton(
              label: 'Kirim Laporan',
              loading: _submitting,
              onPressed: _submit,
              icon: Icons.send_rounded,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF111827)),
              ),
              if (subtitle != null) ...[
                const Spacer(),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9CA3AF))),
              ],
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildInputLabel(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151)),
      );

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: Color(primaryColor), width: 1.5)),
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }
}
