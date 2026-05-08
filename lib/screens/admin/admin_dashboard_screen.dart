// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../models/models.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../login_screen.dart';
import 'admin_detail_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Report> _reports = [];
  bool _loading = true;
  String _filterStatus = 'semua';

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _loading = true);
    try {
      final reports = await SupabaseService.getAllReports();
      if (mounted) setState(() { _reports = reports; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Report> get _filtered {
    if (_filterStatus == 'semua') return _reports;
    return _reports.where((r) => r.status == _filterStatus).toList();
  }

  Map<String, int> get _stats => {
    'total': _reports.length,
    'pending': _reports.where((r) => r.status == 'pending').length,
    'proses': _reports.where((r) => r.status == 'proses').length,
    'selesai': _reports.where((r) => r.status == 'selesai').length,
  };

  Future<void> _logout() async {
    await SupabaseService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(primaryColor)))
          : RefreshIndicator(
              color: const Color(primaryColor),
              onRefresh: _loadReports,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 170,
                    pinned: true,
                    backgroundColor: const Color(0xFF1E1B4B),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF1E1B4B), Color(0xFF3730A3)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.shield_rounded, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text('Admin', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 22),
                                  onPressed: _logout,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text('Dashboard Admin',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                            const Text('Kelola semua laporan kerusakan',
                                style: TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStats(),
                          const SizedBox(height: 20),
                          const SectionHeader('Semua Laporan'),
                          _buildFilterChips(),
                          const SizedBox(height: 12),
                          if (_filtered.isEmpty)
                            EmptyState(
                              emoji: '📋',
                              title: 'Tidak ada laporan',
                              subtitle: _filterStatus == 'semua'
                                  ? 'Belum ada laporan masuk'
                                  : 'Tidak ada laporan dengan status ini',
                            )
                          else
                            ..._filtered.map((r) => _AdminReportCard(
                                  report: r,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AdminDetailScreen(reportId: r.id),
                                      ),
                                    );
                                    _loadReports();
                                  },
                                )),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStats() {
    final items = [
      {'label': 'Total', 'value': _stats['total'], 'color': 0xFF4F46E5, 'emoji': '📊'},
      {'label': 'Menunggu', 'value': _stats['pending'], 'color': 0xFFF59E0B, 'emoji': '⏳'},
      {'label': 'Diproses', 'value': _stats['proses'], 'color': 0xFF3B82F6, 'emoji': '🔧'},
      {'label': 'Selesai', 'value': _stats['selesai'], 'color': 0xFF10B981, 'emoji': '✅'},
    ];
    return Row(
      children: items.map((item) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          child: Column(
            children: [
              Text(item['emoji'] as String, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              Text('${item['value']}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(item['color'] as int))),
              Text(item['label'] as String,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF))),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'semua', 'label': 'Semua'},
      {'key': 'pending', 'label': 'Menunggu'},
      {'key': 'proses', 'label': 'Diproses'},
      {'key': 'selesai', 'label': 'Selesai'},
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final active = _filterStatus == f['key'];
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = f['key']!),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF1E1B4B) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? const Color(0xFF1E1B4B) : const Color(0xFFE5E7EB),
                ),
              ),
              child: Text(f['label']!,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : const Color(0xFF6B7280))),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AdminReportCard extends StatelessWidget {
  final Report report;
  final VoidCallback? onTap;

  const _AdminReportCard({required this.report, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(report.category?.icon ?? '🔧', style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(report.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827)),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                StatusBadge(report.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF9CA3AF)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(report.locationName,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 13, color: Color(0xFF9CA3AF)),
                const SizedBox(width: 4),
                Text(report.reporterName ?? 'Mahasiswa',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                const Spacer(),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF9CA3AF)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}