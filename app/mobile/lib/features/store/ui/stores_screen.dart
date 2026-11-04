import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/store_provider.dart';
import '../../akun/providers/users_provider.dart';
import '../../akun/ui/users_screen.dart';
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
    String selectedTier = (store.tier == 'pro') ? 'pro' : 'free';
    int selectedDuration = 12; // 1 = 1 month, 12 = 1 year, 0 = lifetime
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isPro = selectedTier == 'pro';

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00AA5B).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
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
                        'Ubah Paket Toko',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
                    'Pilih Paket:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          avatar: Icon(
                            Icons.storefront_outlined,
                            size: 16,
                            color: !isPro
                                ? const Color(0xFF475569)
                                : Colors.grey,
                          ),
                          label: const Center(child: Text('FREE (100 item)')),
                          selected: !isPro,
                          selectedColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: !isPro
                                ? const Color(0xFF1E293B)
                                : Colors.grey[600],
                            fontWeight: !isPro
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onSelected: (val) {
                            if (val)
                              setDialogState(() => selectedTier = 'free');
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          avatar: Icon(
                            Icons.stars_rounded,
                            size: 16,
                            color: isPro
                                ? const Color(0xFF00AA5B)
                                : Colors.grey,
                          ),
                          label: const Center(child: Text('PRO (10k item)')),
                          selected: isPro,
                          selectedColor: const Color(
                            0xFF00AA5B,
                          ).withOpacity(0.15),
                          labelStyle: TextStyle(
                            color: isPro
                                ? const Color(0xFF00AA5B)
                                : Colors.grey[600],
                            fontWeight: isPro
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onSelected: (val) {
                            if (val) setDialogState(() => selectedTier = 'pro');
                          },
                        ),
                      ),
                    ],
                  ),
                  if (isPro) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Masa Aktif Pro:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('1 Bulan'),
                          selected: selectedDuration == 1,
                          onSelected: (val) {
                            if (val) setDialogState(() => selectedDuration = 1);
                          },
                        ),
                        ChoiceChip(
                          label: const Text('1 Tahun'),
                          selected: selectedDuration == 12,
                          onSelected: (val) {
                            if (val)
                              setDialogState(() => selectedDuration = 12);
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Lifetime'),
                          selected: selectedDuration == 0,
                          onSelected: (val) {
                            if (val) setDialogState(() => selectedDuration = 0);
                          },
                        ),
                      ],
                    ),
                  ],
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        try {
                          final repo = ref.read(storeRepositoryProvider);
                          if (selectedTier == 'free') {
                            await repo.updateStore(
                              id: store.id,
                              name: store.name,
                              tier: 'free',
                              maxItems: 100,
                              subscriptionStatus: 'active',
                              clearSubscriptionExpiresAt: true,
                            );
                          } else {
                            if (selectedDuration == 0) {
                              await repo.updateStore(
                                id: store.id,
                                name: store.name,
                                tier: 'pro',
                                maxItems: 10000,
                                subscriptionStatus: 'active',
                                clearSubscriptionExpiresAt: true,
                              );
                            } else {
                              await repo.approveSubscription(
                                storeId: store.id,
                                tier: 'pro',
                                durationMonths: selectedDuration,
                                note: 'Dev quick tier change',
                              );
                            }
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            showTopSnackBar(
                              context,
                              'Berhasil mengubah paket ${store.name} ke ${selectedTier.toUpperCase()}!',
                              backgroundColor: const Color(0xFF00AA5B),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSubmitting = false);
                          if (mounted) {
                            showTopSnackBar(
                              context,
                              'Gagal mengubah paket: $e',
                              backgroundColor: Colors.red[700],
                            );
                          }
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan'),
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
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
                          final isCurrentStore =
                              auth.role != 'dev' && auth.storeId == store.id;
                          final isPrimary = store.id == 1;
                          final canSwitchStore = auth.role != 'dev';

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
                                        ? const Color(
                                            0xFF00AA5B,
                                          ).withOpacity(0.5)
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                                                          color: Color(
                                                            0xFF0F172A,
                                                          ),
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
                                                    InkWell(
                                                      onTap: auth.role == 'dev'
                                                          ? () =>
                                                                _showApproveSubscriptionDialog(
                                                                  store,
                                                                )
                                                          : null,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5,
                                                          ),
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 7,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color:
                                                              store.tier ==
                                                                  'pro'
                                                              ? const Color(
                                                                  0xFF00AA5B,
                                                                ).withOpacity(
                                                                  0.12,
                                                                )
                                                              : const Color(
                                                                  0xFF64748B,
                                                                ).withOpacity(
                                                                  0.12,
                                                                ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                5,
                                                              ),
                                                          border: Border.all(
                                                            color:
                                                                store.tier ==
                                                                    'pro'
                                                                ? const Color(
                                                                    0xFF00AA5B,
                                                                  ).withOpacity(
                                                                    0.4,
                                                                  )
                                                                : const Color(
                                                                    0xFF64748B,
                                                                  ).withOpacity(
                                                                    0.25,
                                                                  ),
                                                            width: 0.8,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Icon(
                                                              store.tier ==
                                                                      'pro'
                                                                  ? Icons
                                                                        .stars_rounded
                                                                  : Icons
                                                                        .inventory_2_outlined,
                                                              size: 12,
                                                              color:
                                                                  store.tier ==
                                                                      'pro'
                                                                  ? const Color(
                                                                      0xFF00AA5B,
                                                                    )
                                                                  : const Color(
                                                                      0xFF64748B,
                                                                    ),
                                                            ),
                                                            const SizedBox(
                                                              width: 3,
                                                            ),
                                                            Text(
                                                              store.tier ==
                                                                      'pro'
                                                                  ? 'PRO'
                                                                  : 'FREE',
                                                              style: TextStyle(
                                                                fontSize: 10.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color:
                                                                    store.tier ==
                                                                        'pro'
                                                                    ? const Color(
                                                                        0xFF00AA5B,
                                                                      )
                                                                    : const Color(
                                                                        0xFF475569,
                                                                      ),
                                                                letterSpacing:
                                                                    0.4,
                                                              ),
                                                            ),
                                                            if (auth.role ==
                                                                'dev') ...[
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              const Icon(
                                                                Icons
                                                                    .edit_outlined,
                                                                size: 10,
                                                                color: Color(
                                                                  0xFF64748B,
                                                                ),
                                                              ),
                                                            ],
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    if (store
                                                        .isSubscriptionExpired)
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
                                                              Icons
                                                                  .error_outline,
                                                              size: 11,
                                                              color: Colors.red,
                                                            ),
                                                            SizedBox(width: 3),
                                                            Text(
                                                              'Expired',
                                                              style: TextStyle(
                                                                fontSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color:
                                                                    Colors.red,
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
                                                          color:
                                                              Colors.grey[700],
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      )
                                                    else if (store.tier !=
                                                        'free')
                                                      const Text(
                                                        'Lifetime',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: Color(
                                                            0xFF00AA5B,
                                                          ),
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
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            onSelected: (val) async {
                                              if (val == 'switch') {
                                                await ref
                                                    .read(authProvider.notifier)
                                                    .switchActiveStore(
                                                      store.id,
                                                    );
                                                ref.invalidate(
                                                  currentStoreProvider,
                                                );
                                                ref.invalidate(itemsProvider);
                                                ref.invalidate(storesProvider);
                                                if (context.mounted) {
                                                  showTopSnackBar(
                                                    context,
                                                    'Switched active store to "${store.name}".',
                                                    backgroundColor:
                                                        const Color(0xFF00AA5B),
                                                  );
                                                }
                                              } else if (val == 'edit') {
                                                _showStoreDialog(store: store);
                                              } else if (val == 'approve') {
                                                _showApproveSubscriptionDialog(
                                                  store,
                                                );
                                              } else if (val == 'delete') {
                                                _confirmDelete(store);
                                              }
                                            },
                                            itemBuilder: (context) => [
                                              if (!isCurrentStore &&
                                                  canSwitchStore)
                                                const PopupMenuItem(
                                                  value: 'switch',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .swap_horiz_rounded,
                                                        size: 18,
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Switch to this Store',
                                                        style: TextStyle(
                                                          color: Color(
                                                            0xFF00AA5B,
                                                          ),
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
                                                        Icons
                                                            .workspace_premium_outlined,
                                                        size: 18,
                                                        color: Color(
                                                          0xFF00AA5B,
                                                        ),
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(
                                                        'Ubah Paket (Free / Pro)',
                                                        style: TextStyle(
                                                          color: Color(
                                                            0xFF00AA5B,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (!isPrimary &&
                                                  auth.role == 'dev')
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
                                              onPressed: () => _showStoreDialog(
                                                store: store,
                                              ),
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
                                          if (!isCurrentStore &&
                                              canSwitchStore) ...[
                                            const Spacer(),
                                            SizedBox(
                                              height: 30,
                                              child: OutlinedButton.icon(
                                                onPressed: () async {
                                                  await ref
                                                      .read(
                                                        authProvider.notifier,
                                                      )
                                                      .switchActiveStore(
                                                        store.id,
                                                      );
                                                  ref.invalidate(
                                                    currentStoreProvider,
                                                  );
                                                  ref.invalidate(itemsProvider);
                                                  ref.invalidate(
                                                    storesProvider,
                                                  );
                                                  if (context.mounted) {
                                                    showTopSnackBar(
                                                      context,
                                                      'Switched active store to "${store.name}".',
                                                      backgroundColor:
                                                          const Color(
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
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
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
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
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
        ),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(usersProvider.notifier).fetchUsers();
    });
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

    final maxItems = int.tryParse(_maxItemsCtrl.text.trim());
    final billingNote = _billingNoteCtrl.text.trim().isEmpty
        ? null
        : _billingNoteCtrl.text.trim();

    try {
      final repo = ref.read(storeRepositoryProvider);
      final auth = ref.read(authProvider);
      final isDev = auth.role == 'dev';

      if (widget.store != null) {
        // Dev role cannot edit store profile (name, address, phone), only the owner can
        final name = isDev ? widget.store!.name : _nameCtrl.text.trim();
        final address = isDev
            ? widget.store!.address
            : (_addressCtrl.text.trim().isEmpty
                  ? null
                  : _addressCtrl.text.trim());
        final phone = isDev
            ? widget.store!.phone
            : (_phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim());
        final isCashSession = widget.store!.isCashSessionEnabled;

        await repo.updateStore(
          id: widget.store!.id,
          name: name,
          address: address,
          phone: phone,
          isCashSessionEnabled: isCashSession,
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

        // Also update local printer receipt profile if this is the active store and caller is owner
        if (!isDev && auth.storeId == widget.store!.id) {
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

        final name = _nameCtrl.text.trim();
        final address = _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim();
        final phone = _phoneCtrl.text.trim().isEmpty
            ? null
            : _phoneCtrl.text.trim();

        final newStore = await repo.createStore(
          name: name,
          address: address,
          phone: phone,
          isCashSessionEnabled: true,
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/stores');
            }
          },
        ),
        title: Text(
          isEditing ? 'Store Information' : 'Add New Branch Store',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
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
                        if (isDev && isEditing) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  size: 16,
                                  color: Color(0xFF64748B),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Profil toko (nama, alamat, no. telepon) hanya dapat diedit oleh owner toko.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF475569),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _nameCtrl,
                          enabled: !(isDev && isEditing),
                          decoration: InputDecoration(
                            labelText: 'Store Name *',
                            hintText: 'e.g. Tokoku Rameh - Branch 2',
                            filled: isDev && isEditing,
                            fillColor: isDev && isEditing
                                ? const Color(0xFFF1F5F9)
                                : null,
                            prefixIcon: const Icon(
                              Icons.storefront_rounded,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          validator: (val) {
                            if (isDev && isEditing) return null;
                            if (val == null || val.trim().isEmpty) {
                              return 'Store name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressCtrl,
                          enabled: !(isDev && isEditing),
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Address',
                            hintText: 'e.g. Jl. Raya Darmo No. 45, Surabaya',
                            filled: isDev && isEditing,
                            fillColor: isDev && isEditing
                                ? const Color(0xFFF1F5F9)
                                : null,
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
                          enabled: !(isDev && isEditing),
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone Number',
                            hintText: 'e.g. 081234567890',
                            filled: isDev && isEditing,
                            fillColor: isDev && isEditing
                                ? const Color(0xFFF1F5F9)
                                : null,
                            prefixIcon: const Icon(
                              Icons.phone_outlined,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Dev SaaS Subscription Console
                // Dev SaaS Subscription Console (Simplified)
                if (isDev) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF00AA5B).withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00AA5B).withOpacity(0.04),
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
                                color: const Color(
                                  0xFF00AA5B,
                                ).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.workspace_premium_rounded,
                                color: Color(0xFF00AA5B),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Paket Toko (Dev)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  Text(
                                    'Ubah paket Free atau Pro untuk toko ini',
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

                        // Tier Selection: Free vs Pro
                        Row(
                          children: [
                            _buildTierOption(
                              'free',
                              'FREE',
                              'Max 100 Item',
                              Colors.grey[700]!,
                              const Color(0xFFF1F5F9),
                            ),
                            const SizedBox(width: 10),
                            _buildTierOption(
                              'pro',
                              'PRO',
                              'Max 10k Item',
                              const Color(0xFF00AA5B),
                              const Color(0xFF00AA5B).withOpacity(0.12),
                            ),
                          ],
                        ),

                        if (_tier == 'pro') ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Masa Aktif Pro:',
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
                                  : (_subscriptionExpiresAt!.isBefore(
                                          DateTime.now(),
                                        )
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
                                            : const Color(0xFF00AA5B)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _subscriptionExpiresAt == null
                                        ? 'Lifetime (Tanpa batas waktu)'
                                        : DateFormat('dd MMMM yyyy').format(
                                                _subscriptionExpiresAt!
                                                    .toLocal(),
                                              ) +
                                              (_subscriptionExpiresAt!.isBefore(
                                                    DateTime.now(),
                                                  )
                                                  ? ' (Expired)'
                                                  : ' (' +
                                                        (_subscriptionExpiresAt!
                                                                    .difference(
                                                                      DateTime.now(),
                                                                    )
                                                                    .inDays +
                                                                1)
                                                            .toString() +
                                                        ' hari lagi)'),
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
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _buildExtensionButton(
                                '+1 Bulan',
                                () => _extendSubscription(1),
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
                        ],
                      ],
                    ),
                  ),
                ],

                // ─── Employee Management Section (Dev & Store Context) ──────
                if (isEditing) ...[
                  const SizedBox(height: 16),
                  _buildStoreEmployeesCard(widget.store!),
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
        ),
      ),
    );
  }

  Widget _buildStoreEmployeesCard(StoreModel store) {
    final usersState = ref.watch(usersProvider);
    final auth = ref.watch(authProvider);
    final isOwnerStore = auth.role == 'owner' && auth.storeId == store.id;
    final canManageStoreStaff = auth.role == 'dev' || isOwnerStore;
    final storeUsers = usersState.users
        .where(
          (u) =>
              u.storeId == store.id &&
              (auth.role == 'dev' || (isOwnerStore && u.role != 'dev')),
        )
        .toList();
    final heading = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.people_alt_rounded,
            color: Color(0xFF3B82F6),
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Karyawan & Staff Toko',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                '${storeUsers.length} staff terdaftar di cabang ini',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final addStaffButton = ElevatedButton.icon(
      onPressed: () => _openStaffForm(storeId: store.id),
      icon: const Icon(Icons.add, size: 16),
      label: const Text('Tambah Staff'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00AA5B),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    if (canManageStoreStaff)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: addStaffButton,
                        ),
                      ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: heading),
                  if (canManageStoreStaff) ...[
                    const SizedBox(width: 10),
                    addStaffButton,
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Content
          if (usersState.isLoading && storeUsers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF00AA5B),
                ),
              ),
            )
          else if (storeUsers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.person_off_outlined,
                    size: 36,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada karyawan untuk toko ini.',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tambahkan kasir, admin, atau owner toko ini.',
                    style: TextStyle(fontSize: 11.5, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          else
            Column(
              children: storeUsers.asMap().entries.map((entry) {
                final index = entry.key;
                final user = entry.value;
                final roleColor = UserCard.getRoleColor(user.role);
                final isCurrent =
                    auth.userId == user.id || auth.username == user.username;
                final canManage =
                    auth.role == 'dev' ||
                    (isOwnerStore &&
                        user.storeId == store.id &&
                        user.role != 'dev');

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (index > 0)
                      const Divider(height: 16, color: Color(0xFFF1F5F9)),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: roleColor.withOpacity(0.12),
                          child: Text(
                            (user.username.isNotEmpty ? user.username[0] : 'U')
                                .toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: roleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      user.username,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'You',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  user.role.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: roleColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (canManage) ...[
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Colors.blue,
                            ),
                            tooltip: 'Edit Staff',
                            onPressed: () =>
                                _openStaffForm(storeId: store.id, user: user),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: isCurrent ? Colors.grey : Colors.red,
                            ),
                            tooltip: 'Delete Staff',
                            onPressed: isCurrent
                                ? null
                                : () => _deleteStaff(user),
                          ),
                        ],
                      ],
                    ),
                  ],
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  void _openStaffForm({required int storeId, UserModel? user}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserFormPage(
          user: user,
          callerRole: ref.read(authProvider).role ?? 'owner',
          callerStoreId: storeId,
        ),
      ),
    );
  }

  Future<void> _deleteStaff(UserModel user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun Staff?'),
        content: Text(
          'Yakin ingin menghapus staff "${user.username}"? Akun ini tidak akan dapat login lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ref
          .read(usersProvider.notifier)
          .deleteUser(user.id);
      if (mounted) {
        if (success) {
          showTopSnackBar(
            context,
            'Staff "${user.username}" berhasil dihapus',
            backgroundColor: const Color(0xFF00AA5B),
          );
        } else {
          showTopSnackBar(
            context,
            'Gagal menghapus staff',
            backgroundColor: Colors.red[700],
          );
        }
      }
    }
  }
}
