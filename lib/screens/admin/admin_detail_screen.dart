// lib/screens/admin/admin_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';
import '../../models/models.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class AdminDetailScreen extends StatefulWidget {
  final String reportId;
  const AdminDetailScreen({super.key, required this.reportId});

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  Report? _report;
  bool _loading = true;
  bool _updating = false;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _loading = true);
    try {
      final r = await SupabaseService.getReportDetail(widget.reportId);
      if (mounted) {
        setState(() {
          _report = r;
          _noteCtrl.text = r?.adminNote ?? '';
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _updating = true);
    try {
      await SupabaseService.updateReportStatus(
        reportId: widget.reportId,
        status: newStatus,
        adminNote: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
      );
      await _loadReport();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Status diubah ke "${statusLabel[newStatus]}"'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengubah status.'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  void _confirmUpdate(String newStatus) {
    if (_report?.status == newStatus) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Ubah status ke "${statusLabel[newStatus]}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(newStatus);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E1B4B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: _updating
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Ya, Ubah', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showFullPhoto(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(primaryColor))),
      );
    }
    if (_report == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Laporan tidak ditemukan.')));
    }

    final r = _report!;
    final dateStr = DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(r.createdAt);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Laporan',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 16), child: StatusBadge(r.status)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Info laporan
            _card(children: [
              Row(
                children: [
                  Text(r.category?.icon ?? '🔧', style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827))),
                        Text(r.category?.name ?? '-', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              _infoRow(Icons.person_outline, 'Pelapor', r.reporterName ?? 'Mahasiswa'),
              const SizedBox(height: 8),
              _infoRow(Icons.location_on_outlined, 'Lokasi', r.locationName),
              if (r.latitude != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '📍 GPS: ${r.latitude!.toStringAsFixed(5)}, ${r.longitude!.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF1D4ED8)),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _infoRow(Icons.access_time_rounded, 'Tanggal', dateStr),
            ]),
            const SizedBox(height: 12),

            // Deskripsi
            _card(children: [
              const Text('Deskripsi Kerusakan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827))),
              const SizedBox(height: 10),
              Text(r.description,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF374151), height: 1.6)),
            ]),
            const SizedBox(height: 12),

            // Foto
            if (r.photos.isNotEmpty) ...[
              _card(children: [
                const Text('Foto Kerusakan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827))),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: r.photos.length,
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () => _showFullPhoto(r.photos[i].photoUrl),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 120,
                          margin: const EdgeInsets.only(right: 8),
                          child: CachedNetworkImage(imageUrl: r.photos[i].photoUrl, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
            ],

            // Update Status (Admin Only)
            _card(children: [
              const Row(
                children: [
                  Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF1E1B4B), size: 18),
                  SizedBox(width: 8),
                  Text('Update Status',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827))),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _statusBtn(label: 'Menunggu', emoji: '⏳', color: 0xFFF59E0B,
                      active: r.status == 'pending', onTap: () => _confirmUpdate('pending')),
                  const SizedBox(width: 8),
                  _statusBtn(label: 'Diproses', emoji: '🔧', color: 0xFF3B82F6,
                      active: r.status == 'proses', onTap: () => _confirmUpdate('proses')),
                  const SizedBox(width: 8),
                  _statusBtn(label: 'Selesai', emoji: '✅', color: 0xFF10B981,
                      active: r.status == 'selesai', onTap: () => _confirmUpdate('selesai')),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Catatan untuk Pelapor (opsional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
              const SizedBox(height: 6),
              TextField(
                controller: _noteCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Contoh: Sudah ditindaklanjuti oleh tim teknis...',
                  hintStyle: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 13),
                  filled: true, fillColor: const Color(0xFFF9FAFB),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF1E1B4B), width: 1.5)),
                ),
              ),
            ]),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _statusBtn({
    required String label, required String emoji,
    required int color, required bool active, required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? Color(color).withOpacity(0.12) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: active ? Color(color) : const Color(0xFFE5E7EB), width: active ? 2 : 1),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                  color: active ? Color(color) : const Color(0xFF6B7280))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }
}