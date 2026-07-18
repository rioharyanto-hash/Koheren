import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ui/crm/screens/customer_list_screen.dart';
import '../../ui/crm/screens/customer_form_screen.dart';
import '../../ui/marketing/screens/quotation_list_screen.dart';
import '../../ui/marketing/screens/quotation_form_screen.dart';
import '../../ui/inventory/screens/medicine_list_screen.dart';
import '../../ui/finance/screens/invoice_list_screen.dart';
import '../../ui/survey/screens/survey_list_screen.dart';
import '../../ui/survey/screens/survey_form_screen.dart';
import '../../ui/operations/screens/spk_list_screen.dart';
import '../../ui/operations/screens/spk_form_screen.dart';
import '../../ui/settings/screens/settings_screen.dart';
import '../../ui/settings/screens/master_import_screen.dart';
import '../auth/screens/login_screen.dart';
import '../auth/providers/auth_provider.dart';
import '../dashboard/screens/dashboard_screen.dart';
import '../../domain/auth/entities/user.dart';
import '../../domain/crm/entities/customer.dart';
import '../../domain/marketing/entities/quotation.dart';
import '../../domain/survey/entities/survey.dart';
import '../../domain/operations/entities/spk.dart';

// Router Provider to listen to Auth State changes
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthStateListenable(ref),
    redirect: (context, state) {
      final user = authState.asData?.value;
      final isLoggedIn = user != null;
      final isLoggingIn = state.uri.path == '/login';

      if (!isLoggedIn && !isLoggingIn) return '/login';
      if (isLoggedIn && isLoggingIn) return '/';

      if (isLoggedIn) {
        final path = state.uri.path;

        // Route Guard Logic based on Roles
        if (path.startsWith('/inventory') ||
            path.startsWith('/finance') ||
            path.startsWith('/reports')) {
          if (!user.isAdmin) return '/';
        }

        if (path.startsWith('/crm') || path.startsWith('/surveys')) {
          if (!user.isAdmin && !user.isSales && !user.isSurveyor) return '/';
        }

        if (path.startsWith('/marketing')) {
          if (!user.isAdmin && !user.isSales) return '/';
        }

        if (path.startsWith('/spk')) {
          if (!user.isAdmin &&
              !user.isSales &&
              !user.isSurveyor &&
              !user.isTechnician) {
            return '/';
          }
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) {
          final user = authState.asData?.value;
          return MainLayout(user: user, child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          // CRM
          GoRoute(
            path: '/crm',
            builder: (context, state) => const CustomerListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const CustomerFormScreen(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final customer = state.extra as Customer;
                  return CustomerFormScreen(customer: customer);
                },
              ),
            ],
          ),
          // Survey
          GoRoute(
            path: '/surveys',
            builder: (context, state) => const SurveyListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const SurveyFormScreen(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final survey = state.extra as Survey;
                  return SurveyFormScreen(survey: survey);
                },
              ),
            ],
          ),
          // Operations (SPK)
          GoRoute(
            path: '/spk',
            builder: (context, state) => const SpkListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const SpkFormScreen(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final spk = state.extra as Spk;
                  return SpkFormScreen(spk: spk);
                },
              ),
            ],
          ),
          // Marketing
          GoRoute(
            path: '/marketing',
            builder: (context, state) => const QuotationListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const QuotationFormScreen(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final quotation = state.extra as Quotation;
                  return QuotationFormScreen(quotation: quotation);
                },
              ),
            ],
          ),
          // Inventory
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const MedicineListScreen(),
          ),
          // Finance
          GoRoute(
            path: '/finance',
            builder: (context, state) => const InvoiceListScreen(),
          ),
          // Reports
          GoRoute(
            path: '/reports',
            builder: (context, state) =>
                const PlaceholderScreen(title: 'Laporan'),
          ),
          // Settings
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          // Master Import
          GoRoute(
            path: '/import',
            builder: (context, state) => const MasterImportScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Bridge to convert Riverpod state to Listenable for GoRouter
class _AuthStateListenable extends ChangeNotifier {
  final Ref ref;
  _AuthStateListenable(this.ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
}

class MainLayout extends ConsumerWidget {
  final Widget child;
  final User? user;

  const MainLayout({super.key, required this.child, this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          return Scaffold(
            body: child,
            bottomNavigationBar: MobileBottomNav(user: user),
          );
        } else {
          return Scaffold(
            body: Row(
              children: [
                Sidebar(user: user),
                // Subtle vertical divider between sidebar and content
                Container(
                  width: 1,
                  color:
                      Theme.of(context).dividerTheme.color ??
                      const Color(0xFFE2E8F0),
                ),
                Expanded(child: child),
              ],
            ),
          );
        }
      },
    );
  }
}

class MobileBottomNav extends ConsumerWidget {
  final User? user;
  const MobileBottomNav({super.key, this.user});

  void _navigateTo(BuildContext context, String route) {
    context.go(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String currentRoute = GoRouterState.of(context).uri.path;
    final bool isAdmin = user?.isAdmin == true;
    final bool isSales = user?.isSales == true || isAdmin;
    final bool isSurveyor = user?.isSurveyor == true || isAdmin;
    final bool isTechnician = user?.isTechnician == true || isAdmin;

    // Build dynamic items list based on roles
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.dashboard_rounded, 'label': 'Home', 'route': '/'},
    ];

    if (isSales || isSurveyor) {
      items.add({
        'icon': Icons.people_rounded,
        'label': 'CRM',
        'route': '/crm',
      });
      items.add({
        'icon': Icons.assignment_rounded,
        'label': 'Survey',
        'route': '/surveys',
      });
    }

    if (isSales || isSurveyor || isTechnician) {
      items.add({'icon': Icons.work_rounded, 'label': 'SPK', 'route': '/spk'});
    }

    if (isSales) {
      items.add({
        'icon': Icons.request_quote_rounded,
        'label': 'Penawaran',
        'route': '/marketing',
      });
    }

    if (isAdmin) {
      items.add({
        'icon': Icons.inventory_2_rounded,
        'label': 'Inventori',
        'route': '/inventory',
      });
      items.add({
        'icon': Icons.receipt_long_rounded,
        'label': 'Keuangan',
        'route': '/finance',
      });
      items.add({
        'icon': Icons.bar_chart_rounded,
        'label': 'Laporan',
        'route': '/reports',
      });
    }

    final bool showMore = items.length > 5;
    final displayItems = showMore ? items.sublist(0, 4) : items;
    final moreItems = showMore ? items.sublist(4) : <Map<String, dynamic>>[];

    int selectedIndex = displayItems.indexWhere((item) {
      if (item['route'] == '/') return currentRoute == '/';
      return currentRoute.startsWith(item['route']);
    });

    if (selectedIndex == -1 && showMore) {
      selectedIndex = 4; // Index of "More"
    }
    if (selectedIndex == -1) selectedIndex = 0;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color:
                Theme.of(context).dividerTheme.color ?? const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (showMore && index == 4) {
            _showMoreMenu(context, ref, moreItems);
          } else {
            _navigateTo(context, displayItems[index]['route']);
          }
        },
        destinations: [
          ...displayItems.map(
            (item) => NavigationDestination(
              icon: Icon(item['icon']),
              label: item['label'],
            ),
          ),
          if (showMore)
            const NavigationDestination(
              icon: Icon(Icons.menu_rounded),
              label: 'Menu',
            ),
        ],
      ),
    );
  }

  void _showMoreMenu(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> moreItems,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Menu Lainnya',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...moreItems.map(
            (item) => ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item['icon'], color: colorScheme.primary, size: 20),
              ),
              title: Text(
                item['label'],
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () {
                Navigator.pop(context);
                _navigateTo(context, item['route']);
              },
            ),
          ),
          const Divider(indent: 16, endIndent: 16),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFEF4444),
                size: 20,
              ),
            ),
            title: const Text(
              'Keluar',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              ref.read(authStateProvider.notifier).logout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class Sidebar extends ConsumerWidget {
  final User? user;
  const Sidebar({super.key, this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String currentRoute = GoRouterState.of(context).uri.path;
    final bool isAdmin = user?.isAdmin == true;
    final bool isSales = user?.isSales == true || isAdmin;
    final bool isSurveyor = user?.isSurveyor == true || isAdmin;
    final bool isTechnician = user?.isTechnician == true || isAdmin;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Sidebar has distinct background from content area
    final sidebarBg = isDark
        ? const Color(0xFF1E293B) // Slate-800
        : const Color(0xFFF1F5F9); // Slate-100 (warmer than content)
    final sidebarHeaderBg = isDark
        ? const Color(0xFF0F172A) // Slate-900
        : const Color(0xFFE2E8F0); // Slate-200

    return Container(
      width: 260,
      color: sidebarBg,
      child: Column(
        children: [
          // ── Logo & User Area ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: sidebarHeaderBg,
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFCBD5E1),
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/LOGO APP KOHEREN.jpeg',
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KOHEREN',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: 1.5,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'Pest Control',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // User info pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(
                          0xFF2563EB,
                        ).withValues(alpha: 0.12),
                        child: Text(
                          (user?.name.isNotEmpty == true)
                              ? user!.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Guest',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: isDark
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF2563EB,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                user?.role
                                        .toString()
                                        .split('.')
                                        .last
                                        .toUpperCase() ??
                                    '',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2563EB),
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Navigation Items ──
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _SidebarSectionLabel(label: 'MENU UTAMA', isDark: isDark),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  route: '/',
                  isActive: currentRoute == '/',
                ),
                if (isSales || isSurveyor) ...[
                  _SidebarItem(
                    icon: Icons.people_rounded,
                    label: 'CRM — Nasabah',
                    route: '/crm',
                    isActive: currentRoute.startsWith('/crm'),
                  ),
                  _SidebarItem(
                    icon: Icons.assignment_rounded,
                    label: 'Survey',
                    route: '/surveys',
                    isActive: currentRoute.startsWith('/surveys'),
                  ),
                ],
                if (isSales || isSurveyor || isTechnician) ...[
                  _SidebarItem(
                    icon: Icons.work_rounded,
                    label: 'SPK (Work Order)',
                    route: '/spk',
                    isActive: currentRoute.startsWith('/spk'),
                  ),
                ],
                if (isSales) ...[
                  _SidebarItem(
                    icon: Icons.request_quote_rounded,
                    label: 'Penawaran',
                    route: '/marketing',
                    isActive: currentRoute.startsWith('/marketing'),
                  ),
                ],
                if (isAdmin) ...[
                  const SizedBox(height: 16),
                  _SidebarSectionLabel(label: 'ADMINISTRASI', isDark: isDark),
                  const SizedBox(height: 4),
                  _SidebarItem(
                    icon: Icons.inventory_2_rounded,
                    label: 'Inventori',
                    route: '/inventory',
                    isActive: currentRoute == '/inventory',
                  ),
                  _SidebarItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Keuangan',
                    route: '/finance',
                    isActive: currentRoute == '/finance',
                  ),
                  _SidebarItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Laporan',
                    route: '/reports',
                    isActive: currentRoute == '/reports',
                  ),
                  _SidebarItem(
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                    route: '/settings',
                    isActive: currentRoute == '/settings',
                  ),
                  if (isAdmin)
                    _SidebarItem(
                      icon: Icons.upload_file_rounded,
                      label: 'Master Import',
                      route: '/import',
                      isActive: currentRoute == '/import',
                    ),
                ],
              ],
            ),
          ),

          // ── Logout Button ──
          Container(
            margin: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  ref.read(authStateProvider.notifier).logout();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA)),
                    color: const Color(0xFFFEF2F2),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFEF4444),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Keluar',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarSectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SidebarSectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const activeColor = Color(0xFF2563EB);

    final activeBg = isDark
        ? activeColor.withValues(alpha: 0.15)
        : activeColor.withValues(alpha: 0.08);
    final inactiveText = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => context.go(route),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: isActive
                  ? Border(left: BorderSide(color: activeColor, width: 3))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? activeColor : inactiveText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      color: isActive
                          ? activeColor
                          : (isDark
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF475569)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.construction_rounded,
                size: 48,
                color: isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Modul $title',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Sedang dalam tahap pengembangan...',
              style: TextStyle(
                color: isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF94A3B8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
