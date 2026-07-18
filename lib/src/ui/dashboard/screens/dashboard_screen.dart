import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/auth/entities/user.dart';
import '../../auth/providers/auth_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Inherits from MainLayout background
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(user, isDark),
            const SizedBox(height: 16),
            _buildMockDataBadge(isDark),
            const SizedBox(height: 32),
            _buildRoleBasedContent(context, user, isDark),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Widget _buildWelcomeHeader(User? user, bool isDark) {
    final userName = user?.name ?? 'Pengguna';
    final roleName = user?.role.name.toUpperCase() ?? 'GUEST';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getGreeting()}, $userName 👋',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Selamat datang kembali di Portal KOHEREN. Anda masuk sebagai $roleName.',
                style: TextStyle(
                  fontSize: 15,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMockDataBadge(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B), size: 16),
          SizedBox(width: 6),
          Text(
            'DATA DEMO',
            style: TextStyle(
              color: Color(0xFFF59E0B),
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBasedContent(BuildContext context, User? user, bool isDark) {
    if (user == null) return const SizedBox.shrink();

    if (user.isAdmin || user.isSales) {
      return _buildAdminSalesDashboard(context, isDark);
    } else if (user.isSurveyor) {
      return _buildSurveyorDashboard(context, isDark);
    } else if (user.isTechnician) {
      return _buildTechnicianDashboard(context, isDark);
    }

    return const Center(child: Text('Tidak ada akses ke dashboard ini.'));
  }

  Widget _buildAdminSalesDashboard(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ikhtisar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Periode Tahun Buku ${DateTime.now().year}',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 : 2,
          crossAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          mainAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: MediaQuery.of(context).size.width > 800 ? 1.8 : 1.3,
          children: [
            _buildStatCard(
              title: 'Total Revenue',
              value: 'Rp 145.2M',
              icon: Icons.account_balance_wallet_rounded,
              colorScheme: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)], // Blue
            ),
            _buildStatCard(
              title: 'SPK Aktif',
              value: '12',
              icon: Icons.assignment_turned_in_rounded,
              colorScheme: const [
                Color(0xFF10B981),
                Color(0xFF047857),
              ], // Emerald
            ),
            _buildStatCard(
              title: 'Penawaran (Wait)',
              value: '5',
              icon: Icons.hourglass_top_rounded,
              colorScheme: const [
                Color(0xFFF59E0B),
                Color(0xFFB45309),
              ], // Amber
            ),
            _buildStatCard(
              title: 'Piutang Jatuh Tempo',
              value: '3',
              icon: Icons.warning_rounded,
              colorScheme: const [Color(0xFFEF4444), Color(0xFFB91C1C)], // Red
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          'SPK Menunggu Eksekusi (Terbaru)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernList(
          isDark: isDark,
          items: [
            {
              'title': 'SPK-202310-001',
              'subtitle': 'PT. Maju Bersama',
              'status': 'Besok',
              'icon': Icons.business_rounded,
              'color': const Color(0xFF3B82F6),
            },
            {
              'title': 'SPK-202310-002',
              'subtitle': 'RS. Medika Sehat',
              'status': 'Besok',
              'icon': Icons.local_hospital_rounded,
              'color': const Color(0xFF10B981),
            },
            {
              'title': 'SPK-202310-004',
              'subtitle': 'Hotel Bintang Lima',
              'status': 'Lusa',
              'icon': Icons.hotel_rounded,
              'color': const Color(0xFF8B5CF6),
            },
          ],
        ),
      ],
    );
  }

  Widget _buildSurveyorDashboard(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
          crossAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          mainAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: MediaQuery.of(context).size.width > 800 ? 1.8 : 1.3,
          children: [
            _buildStatCard(
              title: 'Jadwal Survei Hari Ini',
              value: '2',
              icon: Icons.explore_rounded,
              colorScheme: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)], // Blue
            ),
            _buildStatCard(
              title: 'Laporan Selesai (Bulan Ini)',
              value: '14',
              icon: Icons.check_circle_rounded,
              colorScheme: const [
                Color(0xFF10B981),
                Color(0xFF047857),
              ], // Emerald
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          'Daftar Jadwal Survei (Terdekat)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernList(
          isDark: isDark,
          items: [
            {
              'title': 'Gudang Logistik Balaraja',
              'subtitle': 'Hari ini, 10:00 WIB',
              'status': 'Hari ini',
              'icon': Icons.warehouse_rounded,
              'color': const Color(0xFFF59E0B),
            },
            {
              'title': 'Perumahan Bumi Asri',
              'subtitle': 'Hari ini, 14:00 WIB',
              'status': 'Hari ini',
              'icon': Icons.house_rounded,
              'color': const Color(0xFFF59E0B),
            },
            {
              'title': 'Restoran Sedap Rasa',
              'subtitle': 'Besok, 09:00 WIB',
              'status': 'Besok',
              'icon': Icons.restaurant_rounded,
              'color': const Color(0xFF3B82F6),
            },
          ],
        ),
      ],
    );
  }

  Widget _buildTechnicianDashboard(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
          crossAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          mainAxisSpacing: MediaQuery.of(context).size.width > 800 ? 20 : 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: MediaQuery.of(context).size.width > 800 ? 1.8 : 1.3,
          children: [
            _buildStatCard(
              title: 'Tugas SPK Hari Ini',
              value: '3',
              icon: Icons.construction_rounded,
              colorScheme: const [
                Color(0xFFF59E0B),
                Color(0xFFB45309),
              ], // Amber
            ),
            _buildStatCard(
              title: 'Total SPK Diselesaikan',
              value: '45',
              icon: Icons.emoji_events_rounded,
              colorScheme: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)], // Blue
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          'Daftar Tugas (Work Order)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernList(
          isDark: isDark,
          items: [
            {
              'title': 'SPK-202310-001',
              'subtitle': 'Treatment Rayap - Hari ini, 09:00',
              'status': 'Hari ini',
              'icon': Icons.bug_report_rounded,
              'color': const Color(0xFFEF4444),
            },
            {
              'title': 'SPK-202310-002',
              'subtitle': 'Fogging Nyamuk - Hari ini, 13:00',
              'status': 'Hari ini',
              'icon': Icons.air_rounded,
              'color': const Color(0xFFF59E0B),
            },
            {
              'title': 'SPK-202310-003',
              'subtitle': 'Pemasangan Baiting - Besok',
              'status': 'Besok',
              'icon': Icons.architecture_rounded,
              'color': const Color(0xFF3B82F6),
            },
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required List<Color> colorScheme,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colorScheme,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.first.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Icon (Watermark style)
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              icon,
              size: 100,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                ],
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernList({
    required List<Map<String, dynamic>> items,
    required bool isDark,
  }) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        final Color itemColor = item['color'];

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: const Color(0xFF94A3B8).withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: itemColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item['icon'], color: itemColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'],
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: isDark
                                  ? const Color(0xFFF1F5F9)
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['subtitle'],
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: itemColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item['status'],
                        style: TextStyle(
                          color: itemColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
