import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_models.dart';
import '../../../../core/theme/notification_helper.dart';
import 'checkout_sheet_content.dart';

class CartPanel extends ConsumerWidget {
  const CartPanel({super.key});

  Future<void> _editQuantity(
    BuildContext context,
    WidgetRef ref,
    CartItem item,
  ) async {
    final textController = TextEditingController(
      text: item.quantity.toString(),
    );
    final int? newQty = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Quantity for ${item.item.name}'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Quantity'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(textController.text);
              if (val != null && val > 0) {
                Navigator.pop(context, val);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newQty != null) {
      final difference = newQty - item.quantity;
      ref
          .read(transactionProvider.notifier)
          .updateQuantity(item.item.id, difference);
    }
  }

  Future<void> _editCustomPrice(
    BuildContext context,
    WidgetRef ref,
    CartItem item,
  ) async {
    final textController = TextEditingController(
      text: item.customPrice != null
          ? item.customPrice!.toStringAsFixed(0)
          : item.item.price.toStringAsFixed(0),
    );
    final double? newPrice = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Custom Price'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            labelText: 'New Price',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (item.customPrice != null)
            TextButton(
              onPressed: () => Navigator.pop(context, -1.0),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Reset'),
            ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(textController.text);
              if (val != null && val >= 0) {
                Navigator.pop(context, val);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newPrice != null) {
      if (newPrice < 0) {
        ref
            .read(transactionProvider.notifier)
            .setCustomPrice(item.item.id, null);
      } else {
        ref
            .read(transactionProvider.notifier)
            .setCustomPrice(item.item.id, newPrice);
      }
    }
  }

  Future<void> _editDiscount(
    BuildContext context,
    WidgetRef ref,
    double currentDiscount,
  ) async {
    final textController = TextEditingController(
      text: currentDiscount > 0 ? currentDiscount.toStringAsFixed(0) : '',
    );
    final double? newDiscount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Transaction Discount'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            labelText: 'New Discount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (currentDiscount > 0)
            TextButton(
              onPressed: () => Navigator.pop(context, 0.0),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove Discount'),
            ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(textController.text) ?? 0.0;
              Navigator.pop(context, val);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newDiscount != null) {
      ref.read(transactionProvider.notifier).setDiscount(newDiscount);
    }
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    String currentNote,
  ) async {
    final textController = TextEditingController(text: currentNote);
    final String? newNote = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Transaction Note'),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Write a note here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (currentNote.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove Note'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, textController.text.trim());
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newNote != null) {
      ref.read(transactionProvider.notifier).setNote(newNote);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transaksi = ref.watch(transactionProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isTablet = MediaQuery.of(context).size.width > 900;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (!isTablet)
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  Text(
                    'Cart (${transaksi.cart.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  ref.read(transactionProvider.notifier).reset();
                  if (!isTablet) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: transaksi.cart.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final item = transaksi.cart[index];
              return Dismissible(
                key: ValueKey(item.item.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  ref
                      .read(transactionProvider.notifier)
                      .removeFromCart(item.item.id);
                  showTopSnackBar(
                    context,
                    '🗑️ "${item.item.name}" removed from cart',
                  );
                },
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.item.name),
                  subtitle: InkWell(
                    onTap: () => _editCustomPrice(context, ref, item),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.customPrice != null) ...[
                            Text(
                              currencyFormat.format(item.item.price),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            currencyFormat.format(item.currentPrice),
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit, size: 14, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => ref
                            .read(transactionProvider.notifier)
                            .updateQuantity(item.item.id, -1),
                      ),
                      InkWell(
                        onTap: () => _editQuantity(context, ref, item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(6),
                            color: Colors.grey[50],
                          ),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => ref
                            .read(transactionProvider.notifier)
                            .updateQuantity(item.item.id, 1),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Remove Item',
                        onPressed: () => ref
                            .read(transactionProvider.notifier)
                            .removeFromCart(item.item.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(top: BorderSide(color: Colors.grey[200]!)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                // Interactive Tipe Transaksi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Transaction Type',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    DropdownButton<String>(
                      value: transaksi.transactionType,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: 'onsite',
                          child: Text(
                            'Onsite (Pickup)',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'deliver',
                          child: Text(
                            'Delivery',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref
                              .read(transactionProvider.notifier)
                              .setTransactionType(val);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Interactive Notes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Notes',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    InkWell(
                      onTap: () =>
                          _editNote(context, ref, transaksi.note ?? ''),
                      child: Row(
                        children: [
                          Container(
                            constraints: const BoxConstraints(maxWidth: 150),
                            child: Text(
                              transaksi.note != null &&
                                      transaksi.note!.isNotEmpty
                                  ? transaksi.note!
                                  : 'Add Note',
                              style: TextStyle(
                                color:
                                    transaksi.note != null &&
                                        transaksi.note!.isNotEmpty
                                    ? Colors.black87
                                    : const Color(0xFF00AA5B),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Color(0xFF00AA5B),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Interactive Discount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Discount',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    InkWell(
                      onTap: () =>
                          _editDiscount(context, ref, transaksi.discount),
                      child: Row(
                        children: [
                          Text(
                            transaksi.discount > 0
                                ? '- ${currencyFormat.format(transaksi.discount)}'
                                : 'Add Discount',
                            style: TextStyle(
                              color: transaksi.discount > 0
                                  ? Colors.red[700]
                                  : const Color(0xFF00AA5B),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: transaksi.discount > 0
                                ? Colors.red[700]
                                : const Color(0xFF00AA5B),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Subtotal',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    Text(
                      currencyFormat.format(transaksi.totalBeforeDiscount),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      currencyFormat.format(transaksi.finalTotal),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          ref.read(transactionProvider.notifier).saveDraft();
                          if (!isTablet) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text('Draft'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: transaksi.cart.isEmpty
                            ? null
                            : () {
                                if (!isTablet) {
                                  Navigator.pop(context);
                                }
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  builder: (context) =>
                                      const CheckoutSheetContent(),
                                );
                              },
                        child: const Text('PAY'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
