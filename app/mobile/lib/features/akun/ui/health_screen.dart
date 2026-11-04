import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/app_info.dart';
import 'package:intl/intl.dart';

final healthLastRefreshedProvider = StateProvider.autoDispose<DateTime?>(
  (ref) => null,
);

final healthProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/health/');
  ref.read(healthLastRefreshedProvider.notifier).state = DateTime.now();
  return response.data as Map<String, dynamic>;
});

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/akun');
            }
          },
        ),
        title: const Text('System Status'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(healthProvider),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: healthAsync.when(
        data: (data) => _buildDashboard(context, ref, data),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF00AA5B)),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load server status',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  style: const TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _restartAPI(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart API?'),
        content: const Text(
          'This will temporarily stop the API server and restart it within 1 second. Unsynchronized offline transactions will remain safe on device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Restart',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final dio = ref.read(dioProvider);
        await dio.post('/health/restart');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Restart signal sent. Reconnecting...'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Restart signal sent: $e')));
        }
      }
    }
  }

  Future<void> _restartMySQL(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart MySQL?'),
        content: const Text(
          'This will temporarily stop the MySQL database and restart it within 1 second. All active database connections will be briefly interrupted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Restart',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final dio = ref.read(dioProvider);
        await dio.post('/health/restart-mysql');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('MySQL restart signal sent. Reconnecting...'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('MySQL restart signal sent: $e')),
          );
        }
      }
    }
  }

  Future<void> _rebootServer(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reboot VPS Server?'),
        content: const Text(
          'This will reboot the entire Virtual Private Server. The server will be unavailable for approximately 1 minute. All application connections will be temporarily disconnected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Reboot',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final dio = ref.read(dioProvider);
        await dio.post('/health/reboot');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reboot signal sent. Server is rebooting...'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Reboot signal sent: $e')));
        }
      }
    }
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> data,
  ) {
    final status = data['status'] as String? ?? 'unknown';
    final lastRefreshed = ref.watch(healthLastRefreshedProvider);

    final dbData = data['database'] as Map<String, dynamic>?;
    final dbStatus = dbData?['status'] as String? ?? 'unknown';
    final uptime = data['uptime'] as String? ?? '-';

    final sysData = data['system'] as Map<String, dynamic>?;
    final memUsage = sysData?['alloc_memory_mb'] as num? ?? 0;
    final memStr = '${memUsage.toStringAsFixed(2)} MB';

    final mysqlMemUsage = dbData?['mysql_memory_mb'] as num? ?? 0;
    final mysqlMemStr = '${mysqlMemUsage.toStringAsFixed(2)} MB';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overall Status Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: status == 'UP' ? const Color(0xFF00AA5B) : Colors.red,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (status == 'UP' ? const Color(0xFF00AA5B) : Colors.red)
                    .withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                status == 'UP'
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                size: 64,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                status == 'UP'
                    ? 'System Operating Normally'
                    : 'System Issues Detected',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Uptime: $uptime',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14,
                ),
              ),
              if (lastRefreshed != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Last checked: ${DateFormat('HH:mm:ss').format(lastRefreshed)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),
        const Text(
          'Service Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 12),

        // Database Card
        _buildDetailCard(
          icon: Icons.storage_rounded,
          title: 'Database (MySQL)',
          value: dbStatus.toUpperCase(),
          valueColor: dbStatus == 'connected'
              ? const Color(0xFF00AA5B)
              : Colors.red,
        ),

        const SizedBox(height: 12),

        // Penggunaan Memori MySQL Card
        _buildDetailCard(
          icon: Icons.pie_chart_outline_rounded,
          title: 'MySQL Memory Usage',
          value: mysqlMemStr,
          valueColor: Colors.orange[800] ?? Colors.orange,
        ),

        const SizedBox(height: 12),

        // Memory Card
        _buildDetailCard(
          icon: Icons.memory_rounded,
          title: 'Go API Memory Usage',
          value: memStr,
          valueColor: Colors.blue,
        ),

        const SizedBox(height: 12),

        // Server Info Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Color(0xFF6B7280),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Environment',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'API Base URL',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      apiBaseUrl,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'App Version',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const Spacer(),
                  Text(
                    AppInfo.fullVersionString,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        const Text(
          'Maintenance Tools (Dev Only)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 12),

        ElevatedButton.icon(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          label: const Text(
            'Restart API Service',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[800],
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => _restartAPI(context, ref),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.storage_rounded, color: Colors.white),
          label: const Text(
            'Restart MySQL Database',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[800],
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => _restartMySQL(context, ref),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(
            Icons.power_settings_new_rounded,
            color: Colors.white,
          ),
          label: const Text(
            'Reboot VPS Server',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => _rebootServer(context, ref),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
