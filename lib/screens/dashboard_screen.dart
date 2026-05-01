// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';
import 'buat_laporan_screen.dart';
import 'detail_laporan_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Profile? _profile;
  List<Report> _reports = [];
  bool _loading = true;
  String _filter = 'semua';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        _goLogin();
        return;
      }
      final profile = await SupabaseService.getProfile(user.id);
      final reports = await SupabaseService.getMyReports(user.id);
      if (mounted) {
        setState(() {
          _profile = profile;
          _reports = reports;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _logout() async {
    await SupabaseService.logout();
    _goLogin();
  }

  List<Report> get _filtered {
    if (_filter == 'semua') return _reports;
    return _reports.where((r) => r.status == _filter).toList();
  }

  Map<String, int> get _stats => {
        'total': _reports.length,
        'pending': _reports.where((r) => r.status == 'pending').length,
        'proses': _reports.where((r) => r.status == 'proses').length,
        'selesai': _reports.where((r) => r.status == 'selesai').length,
      };

  @override
  Widget build(BuildContext context) {
    final firstName = _profile?.fullName.split(' ').first ?? 'Mahasiswa';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                  color: Color(primaryColor)))
          : RefreshIndicator(
              color: const Color(primaryColor),
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  // App Bar
                  SliverAppBar(
                    expandedHeight: 160,
                    pinned: true,
                    backgroundColor: const Color(primaryColor),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF4338CA), Color(primaryColor)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Text('🏫',
                                        style: TextStyle(fontSize: 20)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text('KampusLapor',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18)),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.logout_rounded,
                                      color: Colors.white70, size: 22),
                                  onPressed: _logout,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Halo, $firstName! 👋',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
                          // Stats cards
                          _buildStatsRow(),
                          const SizedBox(height: 20),

                          // Filter chips
                          const SectionHeader('Laporan Saya'),
                          _buildFilterChips(),
                          const SizedBox(height: 12),

                          // Report list
                          if (_filtered.isEmpty)
                            EmptyState(
                              emoji: '📋',
                              title: _filter == 'semua'
                                  ? 'Belum ada laporan'
                                  : 'Tidak ada laporan "$_filter"',
                              subtitle: _filter == 'semua'
                                  ? 'Tap tombol + untuk membuat laporan pertamamu'
                                  : 'Coba filter lain',
                            )
                          else
                            ..._filtered.map((r) => ReportCard(
                                  report: r,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DetailLaporanScreen(reportId: r.id),
                                      ),
                                    );
                                    _loadData();
                                  },
                                )),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BuatLaporanScreen()),
          );
          _loadData();
        },
        backgroundColor: const Color(primaryColor),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Buat Laporan',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildStatsRow() {
    final items = [
      {'label': 'Total', 'value': _stats['total'], 'color': 0xFF4F46E5, 'emoji': '📊'},
      {'label': 'Menunggu', 'value': _stats['pending'], 'color': 0xFFF59E0B, 'emoji': '⏳'},
      {'label': 'Proses', 'value': _stats['proses'], 'color': 0xFF3B82F6, 'emoji': '🔧'},
      {'label': 'Selesai', 'value': _stats['selesai'], 'color': 0xFF10B981, 'emoji': '✅'},
    ];

    return Row(
      children: items.map((item) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(item['emoji'] as String,
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  '${item['value']}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(item['color'] as int),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['label'] as String,
                  style: const TextStyle(
                      fontSize: 10, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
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
          final active = _filter == f['key'];
          return GestureDetector(
            onTap: () => setState(() => _filter = f['key']!),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active
                    ? const Color(primaryColor)
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active
                      ? const Color(primaryColor)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Text(
                f['label']!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : const Color(0xFF6B7280),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
