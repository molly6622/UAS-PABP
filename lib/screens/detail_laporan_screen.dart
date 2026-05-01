// lib/screens/detail_laporan_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class DetailLaporanScreen extends StatefulWidget {
  final String reportId;
  const DetailLaporanScreen({super.key, required this.reportId});

  @override
  State<DetailLaporanScreen> createState() => _DetailLaporanScreenState();
}

class _DetailLaporanScreenState extends State<DetailLaporanScreen> {
  Report? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _loading = true);
    try {
      final r = await SupabaseService.getReportDetail(widget.reportId);
      if (mounted) setState(() { _report = r; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(primaryColor)),
        ),
      );
    }
    if (_report == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Laporan tidak ditemukan.')),
      );
    }

    final r = _report!;
    final dateStr = DateFormat('EEEE, d MMMM yyyy – HH:mm', 'id_ID')
        .format(r.createdAt);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFF374151), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Laporan',
            style: TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w700,
                fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: StatusBadge(r.status),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto gallery
            if (r.photos.isNotEmpty) ...[
              SizedBox(
                height: 220,
                child: PageView.builder(
                  itemCount: r.photos.length,
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: r.photos[i].photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: const Color(0xFFF3F4F6),
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: Color(primaryColor)))),
                      errorWidget: (_, __, ___) => Container(
                          color: const Color(0xFFF3F4F6),
                          child: const Icon(Icons.broken_image_outlined,
                              size: 40, color: Color(0xFFD1D5DB))),
                    ),
                  ),
                ),
              ),
              if (r.photos.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Center(
                    child: Text(
                      '${r.photos.length} foto — geser untuk melihat',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF9CA3AF)),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],

            // Info card
            _infoCard(children: [
              _row(Icons.title_rounded, 'Judul', r.title),
              const Divider(height: 20),
              _row(Icons.category_outlined, 'Kategori',
                  '${r.category?.icon ?? ''} ${r.category?.name ?? '-'}'),
              const Divider(height: 20),
              _row(Icons.access_time_rounded, 'Dilaporkan', dateStr),
            ]),
            const SizedBox(height: 12),

            // Lokasi
            _infoCard(children: [
              _row(Icons.location_on_outlined, 'Lokasi', r.locationName),
              if (r.latitude != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.gps_fixed_rounded,
                          size: 13, color: Color(0xFF3B82F6)),
                      const SizedBox(width: 6),
                      Text(
                        'Koordinat GPS: ${r.latitude!.toStringAsFixed(5)}, ${r.longitude!.toStringAsFixed(5)}',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF1D4ED8)),
                      ),
                    ],
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 12),

            // Deskripsi
            Container(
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
                  const Text('Deskripsi Kerusakan',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF111827))),
                  const SizedBox(height: 10),
                  Text(r.description,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF374151),
                          height: 1.6)),
                ],
              ),
            ),

            // Catatan admin (jika ada)
            if (r.adminNote != null && r.adminNote!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.admin_panel_settings_rounded,
                            size: 16, color: Color(0xFF059669)),
                        SizedBox(width: 6),
                        Text('Catatan dari Admin',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Color(0xFF065F46))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(r.adminNote!,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF047857),
                            height: 1.5)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required List<Widget> children}) {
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
        children: children,
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF9CA3AF))),
            const SizedBox(height: 2),
            SizedBox(
              width: MediaQuery.of(
                      context) // ignore: use_build_context_synchronously
                  .size
                  .width -
                  80,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827))),
            ),
          ],
        ),
      ],
    );
  }
}
