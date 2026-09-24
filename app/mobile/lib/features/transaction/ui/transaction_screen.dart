import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../providers/transaction_provider.dart';
import '../../item/providers/item_provider.dart';
import '../../../core/theme/notification_helper.dart';
import '../../cash_session/providers/cash_session_provider.dart';
import 'widgets/item_card.dart';
import 'widgets/cart_panel.dart';
import 'widgets/drafts_dialog.dart';
import 'widgets/printer_setup_dialog.dart';

class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({super.key});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cashSessionProvider.notifier).checkActiveSession();
    });
  }

  @override
  void dispose() {
    _searchScrollFocusNodeDispose();
    super.dispose();
  }

  void _searchScrollFocusNodeDispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final searchQuery = ref.read(transactionSearchQueryProvider);
      ref.read(paginatedItemsProvider(searchQuery).notifier).loadNextPage();
    }
  }

  void _handleBarcodeScan(String val) {
    if (val.trim().isEmpty) return;
    final searchQuery = ref.read(transactionSearchQueryProvider);
    final paginatedState = ref.read(paginatedItemsProvider(searchQuery));

    if (paginatedState.items.length == 1) {
      final matchedItem = paginatedState.items.first;
      ref.read(transactionProvider.notifier).addToCart(matchedItem);
      showTopSnackBar(context, '📥 "${matchedItem.name}" added!');
      _searchController.clear();
      ref.read(transactionSearchQueryProvider.notifier).state = '';
      _searchFocusNode.requestFocus();
    } else {
      _searchFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(transactionSearchQueryProvider);
    final paginatedState = ref.watch(paginatedItemsProvider(searchQuery));
    final transaksi = ref.watch(transactionProvider);
    final isTablet = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const PrinterSetupDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.folder_open_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const DraftsDialog(),
              );
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Item Selection Area (1:1 Ratio on Wide Screens)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SearchBar(
                    focusNode: _searchFocusNode,
                    controller: _searchController,
                    hintText: 'Search items...',
                    leading: const Icon(Icons.search),
                    trailing: searchQuery.isNotEmpty
                        ? [
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                        .read(
                                          transactionSearchQueryProvider
                                              .notifier,
                                        )
                                        .state =
                                    '';
                                _searchFocusNode.requestFocus();
                              },
                            ),
                          ]
                        : null,
                    onChanged: (val) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        if (mounted) {
                          ref
                                  .read(transactionSearchQueryProvider.notifier)
                                  .state =
                              val;
                        }
                      });
                    },
                    onSubmitted: (val) {
                      _handleBarcodeScan(val);
                    },
                  ),
                ),
                Expanded(
                  child:
                      paginatedState.items.isEmpty && paginatedState.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : paginatedState.items.isEmpty
                      ? const Center(child: Text('No items found.'))
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.only(
                            bottom: 12 +
                                (transaksi.cart.isEmpty && !isTablet
                                    ? MediaQuery.paddingOf(context).bottom
                                    : 0),
                          ),
                          itemCount:
                              paginatedState.items.length +
                              (paginatedState.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= paginatedState.items.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return ItemCard(
                              item: paginatedState.items[index],
                              onTap: () => ref
                                  .read(transactionProvider.notifier)
                                  .addToCart(paginatedState.items[index]),
                            );
                          },
                        ),
                ),
                if (!isTablet && transaksi.cart.isNotEmpty)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (context) => SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.80,
                              child: const CartPanel(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'View Cart (${transaksi.cart.length})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _currencyFormat.format(transaksi.finalTotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Cart Area (1:1 Ratio on Wide Screens)
          if (isTablet)
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: Colors.grey[200]!)),
                  color: Colors.white,
                ),
                child: const CartPanel(),
              ),
            ),
        ],
      ),
      bottomSheet: null,
    );
  }
}
