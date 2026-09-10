import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/transaction_models.dart';
import '../../../../core/ui/item_image.dart';
import '../../../../core/theme/notification_helper.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onTap;

  const ItemCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isOutOfStock = item.isStockManaged && (item.stock <= 0);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (isOutOfStock) {
            showTopSnackBar(
              context,
              '\u26a0\ufe0f "${item.name}" is out of stock! Please restock first.',
              backgroundColor: Colors.red[700],
            );
          } else {
            onTap();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Image Thumbnail with Stock Badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: ItemImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (isOutOfStock)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'SOLD OUT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Item Name and Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          currencyFormat.format(item.price),
                          style: const TextStyle(
                            color: Color(0xFF00AA5B),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        if (item.isStockManaged) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? Colors.red.withValues(alpha: 0.1)
                                  : (item.stock < 5
                                        ? Colors.amber.withValues(alpha: 0.15)
                                        : const Color(
                                            0xFF00AA5B,
                                          ).withValues(alpha: 0.1)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isOutOfStock
                                  ? 'Sold Out'
                                  : (item.stock < 5
                                        ? 'Stock: ${item.stock} (Low)'
                                        : 'Stock: ${item.stock}'),
                              style: TextStyle(
                                color: isOutOfStock
                                    ? Colors.red[700]
                                    : (item.stock < 5
                                          ? Colors.amber[900]
                                          : const Color(0xFF00AA5B)),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        if (item.description != null &&
                            item.description!.trim().isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              item.description!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Action Button (+)
              IconButton.filledTonal(
                icon: const Icon(Icons.add, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: isOutOfStock
                      ? Colors.grey.shade100
                      : const Color(0xFFE8F5E9),
                  foregroundColor: isOutOfStock
                      ? Colors.grey
                      : const Color(0xFF00AA5B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(36, 36),
                ),
                onPressed: () {
                  if (isOutOfStock) {
                    showTopSnackBar(
                      context,
                      '\u26a0\ufe0f "${item.name}" is out of stock! Please restock first.',
                      backgroundColor: Colors.red[700],
                    );
                  } else {
                    onTap();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
