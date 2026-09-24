import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpgradeProSheet extends StatelessWidget {
  final String? featureName;

  const UpgradeProSheet({super.key, this.featureName});

  static void show(BuildContext context, {String? featureName}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UpgradeProSheet(featureName: featureName),
    );
  }

  void _contactAdmin(BuildContext context) async {
    const message =
        'Halo Admin Tokoku Rameh, saya ingin upgrade akun toko saya ke Tokoku Rameh Pro.';
    final whatsappUrl = Uri.parse(
      'https://wa.me/6281234567890?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Silakan hubungi administrator untuk upgrade ke Pro.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Crown icon badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Title
          const Text(
            'Upgrade ke Tokoku Rameh PRO',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Subtitle / context
          Text(
            featureName != null
                ? 'Fitur "$featureName" merupakan fitur eksklusif Tokoku Rameh Pro.'
                : 'Buka semua fitur profesional untuk mempercepat pertumbuhan bisnis Anda.',
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Benefits List
          _buildBenefitItem(
            icon: Icons.inventory_rounded,
            title: 'Katalog Produk hingga 10.000 Item',
            desc:
                'Tambah produk hingga 10.000 item (batas akun Free: 100 produk).',
          ),
          const SizedBox(height: 12),
          _buildBenefitItem(
            icon: Icons.fact_check_rounded,
            title: 'Audit Log Stok & Histori Mutasi',
            desc:
                'Pantau rekam jejak keluar masuk dan mutasi stok secara transparan.',
          ),
          const SizedBox(height: 12),
          _buildBenefitItem(
            icon: Icons.receipt_long_rounded,
            title: 'Faktur Suplier (PO Bills)',
            desc: 'Pencatatan pembelian barang masuk dan pelunasan suplier.',
          ),
          const SizedBox(height: 12),
          _buildBenefitItem(
            icon: Icons.badge_outlined,
            title: 'Absensi Karyawan & Multi-Kasir',
            desc:
                'Catat kehadiran staf kasir dan kelola hak akses staf tak terbatas.',
          ),
          const SizedBox(height: 12),
          _buildBenefitItem(
            icon: Icons.download_rounded,
            title: 'Ekspor Data CSV',
            desc: 'Ekspor inventaris dan katalog toko ke file CSV kapan saja.',
          ),
          const SizedBox(height: 28),

          // Upgrade Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00AA5B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
              label: const Text(
                'Hubungi Admin / Upgrade Sekarang',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              onPressed: () => _contactAdmin(context),
            ),
          ),
          const SizedBox(height: 8),

          // Close button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Nanti Saja',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF00AA5B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                desc,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
