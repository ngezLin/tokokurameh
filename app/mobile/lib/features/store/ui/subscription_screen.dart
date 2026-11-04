import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/subscription_model.dart';
import '../providers/subscription_provider.dart';

const _subscriptionWhatsApp = '6285336047865';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  String _selectedTier = 'pro';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(subscriptionProvider.notifier).fetchStatus();
    });
  }

  Future<void> _openWhatsApp({String? storeName, int? storeId}) async {
    final storeDetails = storeName != null && storeId != null
        ? '\n\nNama Toko: $storeName (ID: #$storeId)'
        : '';
    final message =
        'Halo Admin Tokoku Rameh, saya ingin bertanya mengenai paket ${_selectedTier.toUpperCase()}.$storeDetails';

    final uri = Uri.parse(
      'https://wa.me/$_subscriptionWhatsApp?text=${Uri.encodeComponent(message)}',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tidak dapat membuka WhatsApp. Silakan hubungi: 0853-3604-7865',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionProvider);
    final status = subState.status;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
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
        title: const Text('Paket & Langganan Toko'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: subState.isLoading && status == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(subscriptionProvider.notifier).fetchStatus(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Current Subscription Card ---
                    if (status != null) _buildCurrentPlanCard(status),
                    const SizedBox(height: 24),

                    // --- Plan Selection Title ---
                    const Text(
                      'Pilih Paket Upgrade Toko',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tingkatkan kapasitas produk dan aktifkan fitur laporan lengkap',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Plan Card (Pro)
                    _buildPlanCard(
                      tier: 'pro',
                      name: 'Tokoku Rameh Pro',
                      badge: 'Rekomendasi',
                      features: const [
                        'Hingga 10.000 item produk',
                        'Hingga 10 akun staf & kasir',
                        'Kustomisasi watermark/footer struk',
                        'Riwayat transaksi tanpa batas',
                        'Audit kartu stok & inventory log',
                        'Purchase Order (PO) & tagihan supplier',
                        'Absensi staf & rekap kehadiran',
                        'Ekspor data CSV & laporan laba',
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Max Plan (On Progress)
                    _buildMaxComingSoonCard(),
                    const SizedBox(height: 24),

                    // Contact the admin for subscription information.
                    ElevatedButton.icon(
                      onPressed: () => _openWhatsApp(
                        storeName: status?.storeName,
                        storeId: status?.storeId,
                      ),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        'WhatsApp 0853-3604-7865',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF25D366,
                        ), // WhatsApp Green
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 2,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCurrentPlanCard(SubscriptionStatusResponse status) {
    Color badgeColor;
    IconData badgeIcon;
    String badgeText;

    if (status.tier == 'max') {
      badgeColor = Colors.purple;
      badgeIcon = Icons.rocket_launch;
      badgeText = 'MAX';
    } else if (status.tier == 'pro') {
      badgeColor = const Color(0xFF00AA5B);
      badgeIcon = Icons.workspace_premium;
      badgeText = 'PRO';
    } else {
      badgeColor = Colors.grey.shade700;
      badgeIcon = Icons.storefront;
      badgeText = 'FREE';
    }

    final itemProgress = (status.maxItems > 0)
        ? (status.currentItemCount / status.maxItems).clamp(0.0, 1.0)
        : 0.0;

    final userProgress = (status.maxUsers > 0)
        ? (status.currentUserCount / status.maxUsers).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, color: badgeColor, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (status.subscriptionExpiresAt != null)
                Text(
                  '${status.daysRemaining} hari tersisa',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: status.daysRemaining <= 3
                        ? Colors.red
                        : Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            status.storeName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            status.subscriptionExpiresAt != null
                ? 'Berlaku hingga: ${DateFormat('dd MMMM yyyy').format(status.subscriptionExpiresAt!)}'
                : 'Paket Gratis Selamanya',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const Divider(height: 24),

          // Quota: Items
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kapasitas Item Produk',
                style: TextStyle(fontSize: 13),
              ),
              Text(
                '${status.currentItemCount} / ${status.maxItems}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: itemProgress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                itemProgress > 0.9 ? Colors.red : const Color(0xFF00AA5B),
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 14),

          // Quota: Staff
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Akun Pengguna & Staf',
                style: TextStyle(fontSize: 13),
              ),
              Text(
                '${status.currentUserCount} / ${status.maxUsers}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: userProgress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                userProgress > 0.9 ? Colors.red : Colors.blue,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required String tier,
    required String name,
    required String badge,
    required List<String> features,
  }) {
    final isSelected = _selectedTier == tier;

    return GestureDetector(
      onTap: () => setState(() => _selectedTier = tier),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF00AA5B) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00AA5B).withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00AA5B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Color(0xFF00AA5B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 20),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: Color(0xFF00AA5B),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(f, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaxComingSoonCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tokoku Rameh Max',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Text(
                  'Segera Hadir',
                  style: TextStyle(
                    color: Colors.purple.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Sedang dalam tahap pengembangan untuk multi-cabang terpusat dan kapasitas tanpa batas.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
