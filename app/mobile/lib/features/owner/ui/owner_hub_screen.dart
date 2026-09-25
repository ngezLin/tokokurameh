import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../cash_session/providers/cash_session_provider.dart';
import '../../attendance/providers/attendance_provider.dart';
import '../../store/providers/store_provider.dart';
import '../../store/ui/widgets/upgrade_pro_sheet.dart';

class OwnerHubScreen extends ConsumerWidget {
  const OwnerHubScreen({super.key});

  Future<void> _refreshAll(WidgetRef ref) async {
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(upcomingPOBillsProvider);
    ref.invalidate(currentStoreProvider);
    await ref.read(cashSessionProvider.notifier).checkActiveSession();
    await ref.read(attendanceProvider.notifier).checkTodayStatus();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final storeAsync = ref.watch(currentStoreProvider);
    final currentStore = storeAsync.valueOrNull;
    final storeDisplayName =
        currentStore?.name ??
        (auth.storeId != null ? 'Store #${auth.storeId}' : 'All Branches');

    final statsAsync = ref.watch(dashboardStatsProvider);
    final poBillsAsync = ref.watch(upcomingPOBillsProvider);
    final cashState = ref.watch(cashSessionProvider);
    final attendanceState = ref.watch(attendanceProvider);

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refreshAll(ref),
          color: const Color(0xFF00AA5B),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // ─── Executive Header ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Brand & Store
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TokokuRameh',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    storeDisplayName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blueGrey[600],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // User profile info
                      Text(
                        auth.username ?? 'Owner',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Executive KPI Strip ───────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: statsAsync.when(
                    data: (stats) {
                      final activeSession = cashState.activeSession;
                      final pendingBillsCount =
                          poBillsAsync.valueOrNull?.length ?? 0;
                      final attendanceCount = attendanceState.todayLogs.length;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Primary Revenue Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Today's Store Revenue",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    currencyFormat.format(stats.todayOmzet),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF0F172A),
                                      letterSpacing: -0.5,
                                    ),
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${stats.todayTransactions} transactions completed • Gross: ${currencyFormat.format(stats.todayGrossOmzet)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueGrey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Divider(
                                  height: 24,
                                  color: Color(0xFFF1F5F9),
                                ),
                                Row(
                                  children: [
                                    // Real Earnings
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.trending_up_rounded,
                                                size: 14,
                                                color: Color(0xFF2563EB),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Real Earnings',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.blueGrey[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            currencyFormat.format(
                                              stats.todayProfit,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF2563EB),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'Items with buy price',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      height: 36,
                                      width: 1,
                                      color: const Color(0xFFE2E8F0),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    // Kasbon Today
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.receipt_long_outlined,
                                                size: 14,
                                                color: stats.todayKasbon > 0
                                                    ? const Color(0xFFD97706)
                                                    : const Color(0xFF64748B),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Kasbon Today',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: stats.todayKasbon > 0
                                                      ? const Color(0xFFD97706)
                                                      : Colors.blueGrey[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            currencyFormat.format(
                                              stats.todayKasbon,
                                            ),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: stats.todayKasbon > 0
                                                  ? const Color(0xFFD97706)
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'Unpaid credit',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Quick Status KPI Chips Row
                          Row(
                            children: [
                              // Cash Drawer Shift
                              Expanded(
                                child: _KpiMiniCard(
                                  icon: Icons.account_balance_wallet_rounded,
                                  iconColor: activeSession != null
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFF59E0B),
                                  title: 'Cash Drawer',
                                  value: activeSession != null
                                      ? 'Shift Active'
                                      : 'Shift Closed',
                                  subtitle: activeSession != null
                                      ? currencyFormat.format(
                                          (activeSession['opening_cash']
                                                      as num?)
                                                  ?.toDouble() ??
                                              0,
                                        )
                                      : 'Tap to view',
                                  onTap: () => context.push('/cash-drawer'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Attendance On-duty
                              Expanded(
                                child: _KpiMiniCard(
                                  icon: Icons.badge_rounded,
                                  iconColor: const Color(0xFF3B82F6),
                                  title: 'Staff On Duty',
                                  value: '$attendanceCount Clocked In',
                                  subtitle: 'Tap for records',
                                  onTap: () {
                                    if (currentStore?.isFree ?? false) {
                                      UpgradeProSheet.show(
                                        context,
                                        featureName: 'Absensi Karyawan',
                                      );
                                    } else {
                                      context.push('/attendance-history');
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Pending Bills / Stock Alerts
                              Expanded(
                                child: _KpiMiniCard(
                                  icon: Icons.notifications_active_rounded,
                                  iconColor:
                                      (pendingBillsCount > 0 ||
                                          stats.lowStock > 0)
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFF64748B),
                                  title: 'Alerts',
                                  value:
                                      '${pendingBillsCount + stats.lowStock} Items',
                                  subtitle:
                                      '$pendingBillsCount PO • ${stats.lowStock} Low',
                                  onTap: () {
                                    if (pendingBillsCount > 0) {
                                      if (currentStore?.isFree ?? false) {
                                        UpgradeProSheet.show(
                                          context,
                                          featureName:
                                              'Faktur Suplier (PO Bills)',
                                        );
                                      } else {
                                        context.push('/po-bills');
                                      }
                                    } else {
                                      context.push('/items');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                    loading: () => Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (err, _) => Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Failed to load live metrics: $err',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _refreshAll(ref),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ─── Section Header ────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      const Text(
                        'BUSINESS MODULES',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Modular App Grid ──────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 420
                        ? 4
                        : 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildListDelegate([
                    _ErpAppTile(
                      label: 'Dashboard',
                      icon: Icons.space_dashboard_rounded,
                      gradientColors: const [
                        Color(0xFF8B5CF6),
                        Color(0xFF6D28D9),
                      ],
                      onTap: () => context.push('/dashboard'),
                    ),
                    _ErpAppTile(
                      label: 'Transaction',
                      icon: Icons.point_of_sale_rounded,
                      gradientColors: const [
                        Color(0xFF10B981),
                        Color(0xFF059669),
                      ],
                      onTap: () => context.push('/'),
                    ),
                    _ErpAppTile(
                      label: 'Products',
                      icon: Icons.inventory_2_rounded,
                      gradientColors: const [
                        Color(0xFF3B82F6),
                        Color(0xFF1D4ED8),
                      ],
                      onTap: () => context.push('/items'),
                    ),
                    _ErpAppTile(
                      label: 'PO Bills',
                      icon: Icons.assignment_rounded,
                      gradientColors: const [
                        Color(0xFF6366F1),
                        Color(0xFF4338CA),
                      ],
                      badgeCount: poBillsAsync.valueOrNull?.length,
                      onTap: () {
                        if (currentStore?.isFree ?? false) {
                          UpgradeProSheet.show(
                            context,
                            featureName: 'Faktur Suplier (PO Bills)',
                          );
                        } else {
                          context.push('/po-bills');
                        }
                      },
                    ),
                    _ErpAppTile(
                      label: 'Attendance',
                      icon: Icons.access_time_filled_rounded,
                      gradientColors: const [
                        Color(0xFFF97316),
                        Color(0xFFC2410C),
                      ],
                      onTap: () {
                        if (currentStore?.isFree ?? false) {
                          UpgradeProSheet.show(
                            context,
                            featureName: 'Absensi Karyawan',
                          );
                        } else {
                          context.push('/attendance-history');
                        }
                      },
                    ),
                    _ErpAppTile(
                      label: 'Staff Users',
                      icon: Icons.people_alt_rounded,
                      gradientColors: const [
                        Color(0xFF14B8A6),
                        Color(0xFF0F766E),
                      ],
                      onTap: () => context.push('/users'),
                    ),
                    _ErpAppTile(
                      label: 'Cash Drawer',
                      icon: Icons.account_balance_wallet_rounded,
                      gradientColors: const [
                        Color(0xFF059669),
                        Color(0xFF047857),
                      ],
                      onTap: () => context.push('/cash-drawer'),
                    ),
                    _ErpAppTile(
                      label: 'Transaction History',
                      icon: Icons.history_rounded,
                      gradientColors: const [
                        Color(0xFF06B6D4),
                        Color(0xFF0E7490),
                      ],
                      onTap: () => context.push('/history'),
                    ),
                    _ErpAppTile(
                      label: 'Audit Logs',
                      icon: Icons.fact_check_rounded,
                      gradientColors: const [
                        Color(0xFF64748B),
                        Color(0xFF334155),
                      ],
                      onTap: () {
                        if (currentStore?.isFree ?? false) {
                          UpgradeProSheet.show(
                            context,
                            featureName: 'Audit Log Stok',
                          );
                        } else {
                          context.push('/audit-logs');
                        }
                      },
                    ),
                    _ErpAppTile(
                      label: 'Stores',
                      icon: Icons.store_rounded,
                      gradientColors: const [
                        Color(0xFF8B5CF6),
                        Color(0xFF6D28D9),
                      ],
                      onTap: () => context.push('/stores'),
                    ),
                    _ErpAppTile(
                      label: 'Langganan',
                      icon: Icons.workspace_premium_rounded,
                      gradientColors: const [
                        Color(0xFFF59E0B),
                        Color(0xFFD97706),
                      ],
                      onTap: () => context.push('/subscription'),
                    ),
                    _ErpAppTile(
                      label: 'Settings',
                      icon: Icons.settings_rounded,
                      gradientColors: const [
                        Color(0xFF4B5563),
                        Color(0xFF1F2937),
                      ],
                      onTap: () => context.push('/akun'),
                    ),
                  ]),
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Reusable ERP App Squircle Tile (Odoo Style) ───────────────────────────

class _ErpAppTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;
  final int? badgeCount;

  const _ErpAppTile({
    required this.label,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: gradientColors[0].withOpacity(0.15),
        highlightColor: gradientColors[0].withOpacity(0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Squircle Icon Container
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: gradientColors[1].withOpacity(0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, size: 30, color: Colors.white),
                  ),
                ),

                // Optional Notification Badge
                if (badgeCount != null && badgeCount! > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red[600],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // App Title Label
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
                letterSpacing: -0.2,
                height: 1.15,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Mini KPI Card ─────────────────────────────────────────────────────────

class _KpiMiniCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _KpiMiniCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: iconColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueGrey[500],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 9, color: Colors.blueGrey[400]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
