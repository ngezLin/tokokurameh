import 'package:freezed_annotation/freezed_annotation.dart';

part 'po_bill.freezed.dart';
part 'po_bill.g.dart';

@freezed
abstract class POBillItemModel with _$POBillItemModel {
  const factory POBillItemModel({
    int? id,
    @JsonKey(name: 'po_bill_id') int? poBillId,
    @JsonKey(name: 'item_id') required int itemId,
    @JsonKey(name: 'item_name') @Default('') String itemName,
    @Default(1) int quantity,
    @JsonKey(name: 'cost_price') required double costPrice,
    @Default(0.0) double subtotal,
  }) = _POBillItemModel;

  factory POBillItemModel.fromJson(Map<String, dynamic> json) =>
      _$POBillItemModelFromJson(json);
}

@freezed
abstract class POBillModel with _$POBillModel {
  const factory POBillModel({
    int? id,
    @JsonKey(name: 'invoice_number') required String invoiceNumber,
    @JsonKey(name: 'vendor_name') required String vendorName,
    required double amount,
    @JsonKey(name: 'received_date') required DateTime receivedDate,
    @JsonKey(name: 'due_date') required DateTime dueDate,
    @Default('pending') String status, // 'pending' or 'paid'
    @JsonKey(name: 'paid_date') DateTime? paidDate,
    @JsonKey(name: 'receipt_image') @Default('') String receiptImage,
    @Default('') String notes,
    @JsonKey(name: 'is_received') @Default(false) bool isReceived,
    @JsonKey(name: 'received_at') DateTime? receivedAt,
    @Default([]) List<POBillItemModel> items,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _POBillModel;

  factory POBillModel.fromJson(Map<String, dynamic> json) =>
      _$POBillModelFromJson(json);
}
