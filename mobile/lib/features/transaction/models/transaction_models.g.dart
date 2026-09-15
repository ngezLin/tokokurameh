// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemModel _$ItemModelFromJson(Map<String, dynamic> json) => _ItemModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  sku: json['sku'] as String?,
  description: json['description'] as String?,
  stock: (json['stock'] as num?)?.toInt() ?? 0,
  isStockManaged: json['is_stock_managed'] as bool? ?? true,
  buyPrice: (json['buy_price'] as num?)?.toDouble(),
  price: (json['price'] as num).toDouble(),
  imageUrl: json['image_url'] as String?,
);

Map<String, dynamic> _$ItemModelToJson(_ItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sku': instance.sku,
      'description': instance.description,
      'stock': instance.stock,
      'is_stock_managed': instance.isStockManaged,
      'buy_price': instance.buyPrice,
      'price': instance.price,
      'image_url': instance.imageUrl,
    };

_TransactionItemInput _$TransactionItemInputFromJson(
  Map<String, dynamic> json,
) => _TransactionItemInput(
  itemId: (json['item_id'] as num).toInt(),
  quantity: (json['quantity'] as num).toInt(),
  customPrice: (json['customPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$TransactionItemInputToJson(
  _TransactionItemInput instance,
) => <String, dynamic>{
  'item_id': instance.itemId,
  'quantity': instance.quantity,
  'customPrice': instance.customPrice,
};

_CreateTransactionInput _$CreateTransactionInputFromJson(
  Map<String, dynamic> json,
) => _CreateTransactionInput(
  id: (json['id'] as num?)?.toInt(),
  status: json['status'] as String,
  paymentAmount: (json['paymentAmount'] as num?)?.toDouble(),
  paymentType: json['paymentType'] as String?,
  note: json['note'] as String?,
  transactionType: json['transaction_type'] as String?,
  discount: (json['discount'] as num?)?.toDouble(),
  items: (json['items'] as List<dynamic>)
      .map((e) => TransactionItemInput.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CreateTransactionInputToJson(
  _CreateTransactionInput instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': instance.status,
  'paymentAmount': instance.paymentAmount,
  'paymentType': instance.paymentType,
  'note': instance.note,
  'transaction_type': instance.transactionType,
  'discount': instance.discount,
  'items': instance.items,
};
