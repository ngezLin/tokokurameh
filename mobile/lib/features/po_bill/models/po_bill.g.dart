// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'po_bill.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_POBillItemModel _$POBillItemModelFromJson(Map<String, dynamic> json) =>
    _POBillItemModel(
      id: (json['id'] as num?)?.toInt(),
      poBillId: (json['po_bill_id'] as num?)?.toInt(),
      itemId: (json['item_id'] as num).toInt(),
      itemName: json['item_name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      costPrice: (json['cost_price'] as num).toDouble(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$POBillItemModelToJson(_POBillItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'po_bill_id': instance.poBillId,
      'item_id': instance.itemId,
      'item_name': instance.itemName,
      'quantity': instance.quantity,
      'cost_price': instance.costPrice,
      'subtotal': instance.subtotal,
    };

_POBillModel _$POBillModelFromJson(Map<String, dynamic> json) => _POBillModel(
  id: (json['id'] as num?)?.toInt(),
  invoiceNumber: json['invoice_number'] as String,
  vendorName: json['vendor_name'] as String,
  amount: (json['amount'] as num).toDouble(),
  receivedDate: DateTime.parse(json['received_date'] as String),
  dueDate: DateTime.parse(json['due_date'] as String),
  status: json['status'] as String? ?? 'pending',
  paidDate: json['paid_date'] == null
      ? null
      : DateTime.parse(json['paid_date'] as String),
  receiptImage: json['receipt_image'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  isReceived: json['is_received'] as bool? ?? false,
  receivedAt: json['received_at'] == null
      ? null
      : DateTime.parse(json['received_at'] as String),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => POBillItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$POBillModelToJson(_POBillModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoice_number': instance.invoiceNumber,
      'vendor_name': instance.vendorName,
      'amount': instance.amount,
      'received_date': instance.receivedDate.toIso8601String(),
      'due_date': instance.dueDate.toIso8601String(),
      'status': instance.status,
      'paid_date': instance.paidDate?.toIso8601String(),
      'receipt_image': instance.receiptImage,
      'notes': instance.notes,
      'is_received': instance.isReceived,
      'received_at': instance.receivedAt?.toIso8601String(),
      'items': instance.items,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
