import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos_app/features/transaction/models/transaction_models.dart';
import 'package:pos_app/core/ui/item_image.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onEdit;
  final bool canEdit;
  final bool canSeeBuyPrice;

  const ItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    this.canEdit = true,
    this.canSeeBuyPrice = true,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: canEdit ? onEdit : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: ItemImage(imageUrl: item.imageUrl, fit: BoxFit.cover),
          ),
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            if (item.sku != null && item.sku!.trim().isNotEmpty)
              Text(
                'SKU: ${item.sku!.trim()}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              (item.description != null && item.description!.trim().isNotEmpty)
                  ? item.description!.trim()
                  : '-',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            if (item.isStockManaged)
              Text(
                'Stock: ${item.stock}',
                style: TextStyle(
                  fontSize: 12,
                  color: item.stock <= 0
                      ? Colors.red[700]
                      : (item.stock < 5 ? Colors.amber[900] : Colors.grey[700]),
                  fontWeight: item.stock < 5
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              )
            else
              Text(
                'Unlimited stock',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
          ],
        ),
        trailing: Text(
          currencyFormat.format(item.price),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
      ),
    );
  }
}
