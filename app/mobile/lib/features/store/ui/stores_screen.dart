import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/store_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../item/providers/item_provider.dart';
import '../../../core/theme/notification_helper.dart';
import '../../../services/printer/printer_service.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStoreDialog({StoreModel? store}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => StoreFormScreen(store: store)),
    );
  }

  Future<void> _confirmDelete(StoreModel store) async {
    final role = ref.read(authProvider).role;
    if (role != 'dev') {
      showTopSnackBar(
        context,
        'Only platform administrators can delete branch stores.',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    if (store.id == 1) {
      showTopSnackBar(
        context,
        'Cannot delete primary default store (Store #1).',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text(
              'Delete Store?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${store.name}" (ID #${store.id})? '
          'Staff and transactions linked to this branch may be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(storeRepositoryProvider).deleteStore(store.id);
        if (mounted) {
          showTopSnackBar(context, 'Store deleted successfully.');
        }
      } catch (e) {
        if (mounted) {
          showTopSnackBar(
            context,
            'Failed to delete store: $e',
            backgroundColor: Colors.red[700],
          );
        }
      }
    }
  }

  Future<void> _showApproveSubscriptionDialog(StoreModel store) async {
    String selectedTier = store.tier == 'free' ? 'pro' : store.tier;
    int selectedDuration = 1;
    final noteCtrl = TextEditingController(text: 'Manual bank transfer confirmed');
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00AA5B).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF00AA5B),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Approval Langganan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        store.name,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Tier:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('PRO'),
                        selected: selectedTier == 'pro',
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedTier = 'pro');
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('MAX'),
                        selected: selectedTier == 'max',
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedTier = 'max');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Durasi Perpanjangan:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    value: selectedDuration,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 Bulan')),
                      DropdownMenuItem(value: 3, child: Text('3 Bulan')),
                      DropdownMenuItem(value: 6, child: Text('6 Bulan')),
                      DropdownMenuItem(value: 12, child: Text('1 Tahun (12 Bulan)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedDuration = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Catatan / Referensi Bukti:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      hintText: 'e.g. Bukti transfer BCA a.n Budi',
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00AA5B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        try {
                          await ref.read(storeRepositoryProvider).approveSubscription(
                                storeId: store.id,
                                tier: selectedTier,
                                durationMonths: selectedDuration,
                                note: noteCtrl.text.trim(),
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            showTopSnackBar(
                              context,
                              'Berhasil memperpanjang langganan ${store.name} (${selectedTier.toUpperCase()})!',
                              backgroundColor: const Color(0xFF00AA5B),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSubmitting = false);
                          if (mounted) {
                            showTopSnackBar(
                              context,
                              'Gagal approve langganan: $e',
                              backgroundColor: Colors.red[700],
                            );
                          }
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Approve & Perpanjang'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storesAsync = ref.watch(storesProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Store Management',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(storesProvider),
          ),
        ],
      ),
      floatingActionButton: auth.role == 'dev'
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF00AA5B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_business_rounded),
              label: const Text(
                'Add Store',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () => _showStoreDialog(),
            )
          : null,
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search store name or address...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),

          // Store list
          Expanded(
            child: storesAsync.when(
              data: (stores) {
                final filtered = stores.where((s) {
                  if (_searchQuery.isEmpty) return true;
                  final q = _searchQuery.toLowerCase();
                  return s.name.toLowerCase().contains(q) ||
                      (s.address?.toLowerCase().contains(q) ?? false) ||
                      (s.phone?.toLowerCase().contains(q) ?? false);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.store_mall_directory_outlined,
                          size: 56,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No branch stores registered yet.'
                              : 'No stores match your search.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(storesProvider),
                  color: const Color(0xFF00AA5B),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final store = filtered[index];
                      final isCurrentStore = auth.storeId == store.id;
                      final isPrimary = store.id == 1;
                      final canSwitchStore = auth.role == 'dev';

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showStoreDialog(store: store),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isCurrentStore
                                    ? const Color(0xFF00AA5B).withOpacity(0.5)
                                    : const Color(0xFFE2E8F0),
                                width: isCurrentStore ? 1.5 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF8B5CF6,
                                          ).withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.storefront_rounded,
                                          color: Color(0xFF8B5CF6),
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    store.name,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF0F172A),
                                                    ),
                                                  ),
                                                ),
                                                if (isCurrentStore)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 2,
                                                        ),
                                                    margin:
                                                        const EdgeInsets.only(
                                                          left: 6,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFF00AA5B,
                                                      ).withOpacity(0.12),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: const Text(
                                                      'Active Store',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              isPrimary
                                                  ? 'Primary Branch • ID #${store.id}'
                                                  : 'Branch Store • ID #${store.id}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blueGrey[600],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: store.tier == 'max'
                                                        ? const Color(
                                                            0xFF7C3AED,
                                                          ).withOpacity(0.12)
                                                        : store.tier == 'pro'
                                                        ? const Color(
                                                            0xFFF59E0B,
                                                          ).withOpacity(0.15)
                                                        : const Color(
                                                            0xFF64748B,
                                                          ).withOpacity(0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          5,
                                                        ),
                                                    border: Border.all(
                                                      color: store.tier == 'max'
                                                          ? const Color(
                                                              0xFF7C3AED,
                                                            ).withOpacity(0.4)
                                                          : store.tier == 'pro'
                                                          ? const Color(
                                                              0xFFF59E0B,
                                                            ).withOpacity(0.4)
                                                          : const Color(
                                                              0xFF64748B,
                                                            ).withOpacity(0.25),
                                                      width: 0.8,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      if (store.tier == 'max')
                                                        const Icon(
                                                          Icons
                                                              .workspace_premium,
                                                          size: 12,
                                                          color: Color(
                                                            0xFF7C3AED,
                                                          ),
                                                        )
                                                      else if (store.tier ==
                                                          'pro')
                                                        const Icon(
                                                          Icons.stars_rounded,
                                                          size: 12,
                                                          color: Color(
                                                            0xFFD97706,
                                                          ),
                                                        )
                                                      else
                                                        const Icon(
                                                          Icons
                                                              .inventory_2_outlined,
                                                          size: 12,
                                                          color: Color(
                                                            0xFF64748B,
                                                          ),
                                                        ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        store.tierDisplayName,
                                                        style: TextStyle(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color:
                                                              store.tier ==
                                                                  'max'
                                                              ? const Color(
                                                                  0xFF6D28D9,
                                                                )
                                                              : store.tier ==
                                                                    'pro'
                                                              ? const Color(
                                                                  0xFFB45309,
                                                                )
                                                              : const Color(
                                                                  0xFF475569,
                                                                ),
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                if (store.isSubscriptionExpired)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red
                                                          .withOpacity(0.1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5,
                                                          ),
                                                    ),
                                                    child: const Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons.error_outline,
                                                          size: 11,
                                                          color: Colors.red,
                                                        ),
                                                        SizedBox(width: 3),
                                                        Text(
                                                          'Expired',
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.red,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                else if (store
                                                        .subscriptionExpiresAt !=
                                                    null)
                                                  Text(
                                                    'Exp: ${DateFormat('dd MMM yyyy').format(store.subscriptionExpiresAt!.toLocal())}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: Colors.grey[700],
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  )
                                                else if (store.tier != 'free')
                                                  const Text(
                                                    'Lifetime',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF00AA5B),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                Text(
                                                  '• Max ${store.maxItems} items',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        icon: const Icon(
                                          Icons.more_vert_rounded,
                                          color: Color(0xFF64748B),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        onSelected: (val) async {
                                          if (val == 'switch') {
                                            await ref
                                                .read(authProvider.notifier)
                                                .switchActiveStore(store.id);
                                            ref.invalidate(
                                              currentStoreProvider,
                                            );
                                            ref.invalidate(itemsProvider);
                                            ref.invalidate(storesProvider);
                                            if (context.mounted) {
                                              showTopSnackBar(
                                                context,
                                                'Switched active store to "${store.name}".',
                                                backgroundColor: const Color(
                                                  0xFF00AA5B,
                                                ),
                                              );
                                            }
                                          } else if (val == 'edit') {
                                            _showStoreDialog(store: store);
                                          } else if (val == 'approve') {
                                            _showApproveSubscriptionDialog(store);
                                          } else if (val == 'delete') {
                                            _confirmDelete(store);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          if (!isCurrentStore && canSwitchStore)
                                            const PopupMenuItem(
                                              value: 'switch',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.swap_horiz_rounded,
                                                    size: 18,
                                                    color: Color(0xFF00AA5B),
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Switch to this Store',
                                                    style: TextStyle(
                                                      color: Color(0xFF00AA5B),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.storefront_outlined,
                                                  size: 18,
                                                  color: Color(0xFF334155),
                                                ),
                                                SizedBox(width: 8),
                                                Text('Store Information'),
                                              ],
                                            ),
                                          ),
                                          if (auth.role == 'dev')
                                            const PopupMenuItem(
                                              value: 'approve',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.verified_outlined,
                                                    size: 18,
                                                    color: Color(0xFF00AA5B),
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Perpanjang / Approve Pro',
                                                    style: TextStyle(
                                                      color: Color(0xFF00AA5B),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          if (!isPrimary && auth.role == 'dev')
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .delete_outline_rounded,
                                                    size: 18,
                                                    color: Colors.red,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Delete Store',
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  if (store.address != null &&
                                      store.address!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: Color(0xFF94A3B8),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            store.address!,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  if (store.phone != null &&
                                      store.phone!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.phone_outlined,
                                          size: 16,
                                          color: Color(0xFF94A3B8),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          store.phone!,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 10),

                                  // Bottom actions
                                  Row(
                                    children: [
                                      SizedBox(
                                        height: 30,
                                        child: OutlinedButton.icon(
                                          onPressed: () =>
                                              _showStoreDialog(store: store),
                                          icon: const Icon(
                                            Icons.storefront_outlined,
                                            size: 15,
                                          ),
                                          label: const Text(
                                            'Store Info',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: const Color(
                                              0xFF8B5CF6,
                                            ),
                                            side: const BorderSide(
                                              color: Color(0xFF8B5CF6),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 0,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ),
                                      ),
                                      if (!isCurrentStore &&
                                          canSwitchStore) ...[
                                        const Spacer(),
                                        SizedBox(
                                          height: 30,
                                          child: OutlinedButton.icon(
                                            onPressed: () async {
                                              await ref
                                                  .read(authProvider.notifier)
                                                  .switchActiveStore(store.id);
                                              ref.invalidate(
                                                currentStoreProvider,
                                              );
                                              ref.invalidate(itemsProvider);
                                              ref.invalidate(storesProvider);
                                              if (context.mounted) {
                                                showTopSnackBar(
                                                  context,
                                                  'Switched active store to "${store.name}".',
                                                  backgroundColor: const Color(
                                                    0xFF00AA5B,
                                                  ),
                                                );
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.swap_horiz_rounded,
                                              size: 14,
                                            ),
                                            label: const Text(
                                              'Switch',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(
                                                0xFF00AA5B,
                                              ),
                                              side: const BorderSide(
                                                color: Color(0xFF00AA5B),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 0,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load stores: $err',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(storesProvider),
                        child: const Text('Retry'),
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

class StoreFormScreen extends ConsumerStatefulWidget {
  final StoreModel? store;
  const StoreFormScreen({super.key, this.store});

  @override
  ConsumerState<StoreFormScreen> createState() => _StoreFormScreenState();
}

class _StoreFormScreenState extends ConsumerState<StoreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _phoneCtrl;
  late bool _isCashSessionEnabled;
  bool _isSaving = false;

  // Subscription state for dev role
  late String _tier;
  late String _subscriptionStatus;
  DateTime? _subscriptionExpiresAt;
  bool _clearSubscriptionExpiresAt = false;
  late TextEditingController _maxItemsCtrl;
  String? _billingCycle;
  late TextEditingController _billingNoteCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.store?.name ?? '');
    _addressCtrl = TextEditingController(text: widget.store?.address ?? '');
    _phoneCtrl = TextEditingController(text: widget.store?.phone ?? '');
    _isCashSessionEnabled = widget.store?.isCashSessionEnabled ?? true;

    _tier = widget.store?.tier ?? 'free';
    _subscriptionStatus = widget.store?.subscriptionStatus ?? 'active';
    _subscriptionExpiresAt = widget.store?.subscriptionExpiresAt;
    _maxItemsCtrl = TextEditingController(
      text: '${widget.store?.maxItems ?? (_tier == 'free' ? 100 : 10000)}',
    );
    _billingCycle = widget.store?.billingCycle;
    _billingNoteCtrl = TextEditingController(
      text: widget.store?.billingNote ?? '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _maxItemsCtrl.dispose();
    _billingNoteCtrl.dispose();
    super.dispose();
  }

  void _onTierChanged(String newTier) {
    setState(() {
      _tier = newTier;
      final currentCap = int.tryParse(_maxItemsCtrl.text.trim()) ?? 0;
      if (newTier == 'free') {
        if (currentCap >= 10000 || currentCap == 0) {
          _maxItemsCtrl.text = '100';
        }
      } else {
        if (currentCap <= 100) {
          _maxItemsCtrl.text = '10000';
        }
      }
    });
  }

  void _extendSubscription(int months) {
    setState(() {
      final now = DateTime.now();
      final baseDate =
          (_subscriptionExpiresAt != null &&
              _subscriptionExpiresAt!.isAfter(now))
          ? _subscriptionExpiresAt!
          : now;
      _subscriptionExpiresAt = DateTime(
        baseDate.year,
        baseDate.month + months,
        baseDate.day,
        baseDate.hour,
        baseDate.minute,
      );
      _clearSubscriptionExpiresAt = false;
      _subscriptionStatus = 'active';
    });
  }

  void _setLifetime() {
    setState(() {
      _subscriptionExpiresAt = null;
      _clearSubscriptionExpiresAt = true;
      _subscriptionStatus = 'active';
    });
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initialDate =
        (_subscriptionExpiresAt != null && _subscriptionExpiresAt!.isAfter(now))
        ? _subscriptionExpiresAt!
        : now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() {
        _subscriptionExpiresAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          23,
          59,
          59,
        );
        _clearSubscriptionExpiresAt = false;
        _subscriptionStatus = 'active';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final name = _nameCtrl.text.trim();
    final address = _addressCtrl.text.trim().isEmpty
        ? null
        : _addressCtrl.text.trim();
    final phone = _phoneCtrl.text.trim().isEmpty
        ? null
        : _phoneCtrl.text.trim();
    final maxItems = int.tryParse(_maxItemsCtrl.text.trim());
    final billingNote = _billingNoteCtrl.text.trim().isEmpty
        ? null
        : _billingNoteCtrl.text.trim();

    try {
      final repo = ref.read(storeRepositoryProvider);
      final auth = ref.read(authProvider);
      final isDev = auth.role == 'dev';

      if (widget.store != null) {
        await repo.updateStore(
          id: widget.store!.id,
          name: name,
          address: address,
          phone: phone,
          isCashSessionEnabled: _isCashSessionEnabled,
          tier: isDev ? _tier : null,
          subscriptionStatus: isDev ? _subscriptionStatus : null,
          subscriptionExpiresAt: isDev ? _subscriptionExpiresAt : null,
          clearSubscriptionExpiresAt: isDev
              ? _clearSubscriptionExpiresAt
              : false,
          maxItems: isDev ? maxItems : null,
          billingCycle: isDev ? _billingCycle : null,
          billingNote: isDev ? billingNote : null,
        );

        // Also update local printer receipt profile if this is the active store or user's store
        if (auth.storeId == widget.store!.id || auth.role != 'dev') {
          final printer = ref.read(printerServiceProvider);
          printer.storeName = name;
          printer.storeAddress = address;
          printer.storePhone = phone;
        }

        ref.invalidate(storesProvider);
        ref.invalidate(currentStoreProvider);
        if (mounted) {
          showTopSnackBar(context, 'Store information saved successfully!');
          Navigator.pop(context);
        }
      } else {
        if (!isDev) {
          showTopSnackBar(
            context,
            'Only platform administrators can create branch stores.',
            backgroundColor: Colors.red[700],
          );
          return;
        }

        final newStore = await repo.createStore(
          name: name,
          address: address,
          phone: phone,
          isCashSessionEnabled: _isCashSessionEnabled,
          tier: _tier,
          maxItems: maxItems,
        );

        // If extra subscription options configured on new store, update them
        if (_subscriptionExpiresAt != null ||
            _subscriptionStatus != 'active' ||
            _billingCycle != null ||
            billingNote != null) {
          await repo.updateStore(
            id: newStore.id,
            name: name,
            tier: _tier,
            subscriptionStatus: _subscriptionStatus,
            subscriptionExpiresAt: _subscriptionExpiresAt,
            clearSubscriptionExpiresAt: _clearSubscriptionExpiresAt,
            maxItems: maxItems,
            billingCycle: _billingCycle,
            billingNote: billingNote,
          );
        }

        ref.invalidate(storesProvider);
        ref.invalidate(currentStoreProvider);
        if (mounted) {
          showTopSnackBar(context, 'New store created successfully!');
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          'Failed to save store: $e',
          backgroundColor: Colors.red[700],
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildTierOption(
    String value,
    String label,
    String caption,
    Color activeColor,
    Color activeBg,
  ) {
    final isSelected = _tier == value;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTierChanged(value),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? activeBg : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? activeColor : const Color(0xFFE2E8F0),
                width: isSelected ? 1.8 : 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? activeColor : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? activeColor : const Color(0xFF94A3B8),
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExtensionButton(
    String label,
    VoidCallback onTap, {
    bool isSpecial = false,
    IconData? icon,
  }) {
    return SizedBox(
      height: 30,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: isSpecial
              ? const Color(0xFF00AA5B)
              : (icon != null
                    ? const Color(0xFF8B5CF6)
                    : const Color(0xFF334155)),
          side: BorderSide(
            color: isSpecial
                ? const Color(0xFF00AA5B)
                : (icon != null
                      ? const Color(0xFF8B5CF6).withOpacity(0.5)
                      : const Color(0xFFCBD5E1)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSpecial ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.store != null;
    final auth = ref.watch(authProvider);
    final isDev = auth.role == 'dev';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Store Information' : 'Add New Branch Store',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Store details form card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Store Profile',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Store Name *',
                        hintText: 'e.g. Tokoku Rameh - Branch 2',
                        prefixIcon: const Icon(
                          Icons.storefront_rounded,
                          size: 20,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Store name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _addressCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Address',
                        hintText: 'e.g. Jl. Raya Darmo No. 45, Surabaya',
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          size: 20,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'e.g. 081234567890',
                        prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 6),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Cash Drawer / Sesi Kas Kasir',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      subtitle: const Text(
                        'Wajibkan kasir membuka dan menutup sesi kas per shift',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      value: _isCashSessionEnabled,
                      activeColor: const Color(0xFF00AA5B),
                      onChanged: (val) =>
                          setState(() => _isCashSessionEnabled = val),
                    ),
                  ],
                ),
              ),
            ),

            // Dev SaaS Subscription Console
            if (isDev) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF8B5CF6).withOpacity(0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.04),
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
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5CF6).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Color(0xFF8B5CF6),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SaaS Subscription & Billing',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Dev Console • Kelola paket & masa aktif toko',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 14),

                    // Tier selection
                    const Text(
                      'Paket Layanan (Tier)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTierOption(
                          'free',
                          'FREE',
                          'Max 100 Item',
                          Colors.grey[700]!,
                          const Color(0xFFF1F5F9),
                        ),
                        const SizedBox(width: 8),
                        _buildTierOption(
                          'pro',
                          'PRO',
                          'Max 10k Item',
                          const Color(0xFFD97706),
                          const Color(0xFFFEF3C7),
                        ),
                        const SizedBox(width: 8),
                        _buildTierOption(
                          'max',
                          'MAX',
                          'Max 10k Item',
                          const Color(0xFF7C3AED),
                          const Color(0xFFEDE9FE),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Subscription Status
                    const Text(
                      'Status Langganan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _subscriptionStatus,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'active',
                          child: Text('Active (Aktif)'),
                        ),
                        DropdownMenuItem(
                          value: 'trial',
                          child: Text('Trial (Masa Percobaan)'),
                        ),
                        DropdownMenuItem(
                          value: 'expired',
                          child: Text('Expired (Berakhir / Suspended)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _subscriptionStatus = val);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // Expiry Date & Quick Extension Buttons
                    const Text(
                      'Masa Aktif Langganan (Expires At)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _subscriptionExpiresAt == null
                            ? const Color(0xFFF0FDF4)
                            : (_subscriptionExpiresAt!.isBefore(DateTime.now())
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _subscriptionExpiresAt == null
                              ? const Color(0xFF86EFAC)
                              : (_subscriptionExpiresAt!.isBefore(
                                      DateTime.now(),
                                    )
                                    ? const Color(0xFFFECACA)
                                    : const Color(0xFFCBD5E1)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _subscriptionExpiresAt == null
                                ? Icons.all_inclusive_rounded
                                : (_subscriptionExpiresAt!.isBefore(
                                        DateTime.now(),
                                      )
                                      ? Icons.error_outline_rounded
                                      : Icons.calendar_today_rounded),
                            size: 18,
                            color: _subscriptionExpiresAt == null
                                ? const Color(0xFF16A34A)
                                : (_subscriptionExpiresAt!.isBefore(
                                        DateTime.now(),
                                      )
                                      ? Colors.red
                                      : const Color(0xFF3B82F6)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _subscriptionExpiresAt == null
                                  ? 'Lifetime (Tanpa batas waktu berakhir)'
                                  : '${DateFormat('dd MMMM yyyy, HH:mm').format(_subscriptionExpiresAt!.toLocal())}'
                                        '${_subscriptionExpiresAt!.isBefore(DateTime.now()) ? ' (Expired)' : ' (${_subscriptionExpiresAt!.difference(DateTime.now()).inDays + 1} hari lagi)'}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _subscriptionExpiresAt == null
                                    ? const Color(0xFF16A34A)
                                    : (_subscriptionExpiresAt!.isBefore(
                                            DateTime.now(),
                                          )
                                          ? Colors.red[800]
                                          : const Color(0xFF1E293B)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Quick Perpanjang Waktu:',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildExtensionButton(
                          '+1 Bulan',
                          () => _extendSubscription(1),
                        ),
                        _buildExtensionButton(
                          '+3 Bulan',
                          () => _extendSubscription(3),
                        ),
                        _buildExtensionButton(
                          '+6 Bulan',
                          () => _extendSubscription(6),
                        ),
                        _buildExtensionButton(
                          '+1 Tahun',
                          () => _extendSubscription(12),
                        ),
                        _buildExtensionButton(
                          'Set Lifetime',
                          _setLifetime,
                          isSpecial: true,
                        ),
                        _buildExtensionButton(
                          'Pilih Tanggal',
                          _pickExpiryDate,
                          icon: Icons.edit_calendar_rounded,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Max items cap
                    TextFormField(
                      controller: _maxItemsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Maksimal Item Produk (Item Limit)',
                        hintText: 'e.g. 100 (Free) atau 10000 (Pro/Max)',
                        suffixText: 'item',
                        prefixIcon: const Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                        ),
                        helperText:
                            'Batas kapasitas katalog produk di database toko ini',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Item limit is required';
                        }
                        final n = int.tryParse(val.trim());
                        if (n == null || n <= 0) {
                          return 'Masukkan angka valid > 0';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    // Billing cycle dropdown
                    DropdownButtonFormField<String?>(
                      value: _billingCycle,
                      decoration: InputDecoration(
                        labelText: 'Siklus Tagihan',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            'Belum Diatur',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'monthly',
                          child: Text(
                            'Bulanan (Monthly)',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'annual',
                          child: Text(
                            'Tahunan (Annual)',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'lifetime',
                          child: Text(
                            'Sekali Bayar (Lifetime)',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'custom',
                          child: Text(
                            'Khusus / Custom',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                      onChanged: (val) => setState(() => _billingCycle = val),
                    ),

                    const SizedBox(height: 12),

                    // Billing note
                    TextFormField(
                      controller: _billingNoteCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Catatan Billing / Bukti Transfer',
                        hintText:
                            'e.g. Transfer BCA Rp 150rb tgl 17/09/2026 ref #TRX-8823',
                        prefixIcon: const Icon(
                          Icons.receipt_long_outlined,
                          size: 20,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00AA5B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditing ? 'Save Changes' : 'Create Store',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
