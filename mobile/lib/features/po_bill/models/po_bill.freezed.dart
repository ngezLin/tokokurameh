// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'po_bill.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$POBillItemModel {

 int? get id;@JsonKey(name: 'po_bill_id') int? get poBillId;@JsonKey(name: 'item_id') int get itemId;@JsonKey(name: 'item_name') String get itemName; int get quantity;@JsonKey(name: 'cost_price') double get costPrice; double get subtotal;
/// Create a copy of POBillItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POBillItemModelCopyWith<POBillItemModel> get copyWith => _$POBillItemModelCopyWithImpl<POBillItemModel>(this as POBillItemModel, _$identity);

  /// Serializes this POBillItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POBillItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.poBillId, poBillId) || other.poBillId == poBillId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.itemName, itemName) || other.itemName == itemName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,poBillId,itemId,itemName,quantity,costPrice,subtotal);

@override
String toString() {
  return 'POBillItemModel(id: $id, poBillId: $poBillId, itemId: $itemId, itemName: $itemName, quantity: $quantity, costPrice: $costPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class $POBillItemModelCopyWith<$Res>  {
  factory $POBillItemModelCopyWith(POBillItemModel value, $Res Function(POBillItemModel) _then) = _$POBillItemModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'po_bill_id') int? poBillId,@JsonKey(name: 'item_id') int itemId,@JsonKey(name: 'item_name') String itemName, int quantity,@JsonKey(name: 'cost_price') double costPrice, double subtotal
});




}
/// @nodoc
class _$POBillItemModelCopyWithImpl<$Res>
    implements $POBillItemModelCopyWith<$Res> {
  _$POBillItemModelCopyWithImpl(this._self, this._then);

  final POBillItemModel _self;
  final $Res Function(POBillItemModel) _then;

/// Create a copy of POBillItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? poBillId = freezed,Object? itemId = null,Object? itemName = null,Object? quantity = null,Object? costPrice = null,Object? subtotal = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,poBillId: freezed == poBillId ? _self.poBillId : poBillId // ignore: cast_nullable_to_non_nullable
as int?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as double,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [POBillItemModel].
extension POBillItemModelPatterns on POBillItemModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POBillItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POBillItemModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POBillItemModel value)  $default,){
final _that = this;
switch (_that) {
case _POBillItemModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POBillItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _POBillItemModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'po_bill_id')  int? poBillId, @JsonKey(name: 'item_id')  int itemId, @JsonKey(name: 'item_name')  String itemName,  int quantity, @JsonKey(name: 'cost_price')  double costPrice,  double subtotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POBillItemModel() when $default != null:
return $default(_that.id,_that.poBillId,_that.itemId,_that.itemName,_that.quantity,_that.costPrice,_that.subtotal);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'po_bill_id')  int? poBillId, @JsonKey(name: 'item_id')  int itemId, @JsonKey(name: 'item_name')  String itemName,  int quantity, @JsonKey(name: 'cost_price')  double costPrice,  double subtotal)  $default,) {final _that = this;
switch (_that) {
case _POBillItemModel():
return $default(_that.id,_that.poBillId,_that.itemId,_that.itemName,_that.quantity,_that.costPrice,_that.subtotal);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'po_bill_id')  int? poBillId, @JsonKey(name: 'item_id')  int itemId, @JsonKey(name: 'item_name')  String itemName,  int quantity, @JsonKey(name: 'cost_price')  double costPrice,  double subtotal)?  $default,) {final _that = this;
switch (_that) {
case _POBillItemModel() when $default != null:
return $default(_that.id,_that.poBillId,_that.itemId,_that.itemName,_that.quantity,_that.costPrice,_that.subtotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POBillItemModel implements POBillItemModel {
  const _POBillItemModel({this.id, @JsonKey(name: 'po_bill_id') this.poBillId, @JsonKey(name: 'item_id') required this.itemId, @JsonKey(name: 'item_name') this.itemName = '', this.quantity = 1, @JsonKey(name: 'cost_price') required this.costPrice, this.subtotal = 0.0});
  factory _POBillItemModel.fromJson(Map<String, dynamic> json) => _$POBillItemModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'po_bill_id') final  int? poBillId;
@override@JsonKey(name: 'item_id') final  int itemId;
@override@JsonKey(name: 'item_name') final  String itemName;
@override@JsonKey() final  int quantity;
@override@JsonKey(name: 'cost_price') final  double costPrice;
@override@JsonKey() final  double subtotal;

/// Create a copy of POBillItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POBillItemModelCopyWith<_POBillItemModel> get copyWith => __$POBillItemModelCopyWithImpl<_POBillItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POBillItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _POBillItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.poBillId, poBillId) || other.poBillId == poBillId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.itemName, itemName) || other.itemName == itemName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,poBillId,itemId,itemName,quantity,costPrice,subtotal);

@override
String toString() {
  return 'POBillItemModel(id: $id, poBillId: $poBillId, itemId: $itemId, itemName: $itemName, quantity: $quantity, costPrice: $costPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class _$POBillItemModelCopyWith<$Res> implements $POBillItemModelCopyWith<$Res> {
  factory _$POBillItemModelCopyWith(_POBillItemModel value, $Res Function(_POBillItemModel) _then) = __$POBillItemModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'po_bill_id') int? poBillId,@JsonKey(name: 'item_id') int itemId,@JsonKey(name: 'item_name') String itemName, int quantity,@JsonKey(name: 'cost_price') double costPrice, double subtotal
});




}
/// @nodoc
class __$POBillItemModelCopyWithImpl<$Res>
    implements _$POBillItemModelCopyWith<$Res> {
  __$POBillItemModelCopyWithImpl(this._self, this._then);

  final _POBillItemModel _self;
  final $Res Function(_POBillItemModel) _then;

/// Create a copy of POBillItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? poBillId = freezed,Object? itemId = null,Object? itemName = null,Object? quantity = null,Object? costPrice = null,Object? subtotal = null,}) {
  return _then(_POBillItemModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,poBillId: freezed == poBillId ? _self.poBillId : poBillId // ignore: cast_nullable_to_non_nullable
as int?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as double,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$POBillModel {

 int? get id;@JsonKey(name: 'invoice_number') String get invoiceNumber;@JsonKey(name: 'vendor_name') String get vendorName; double get amount;@JsonKey(name: 'received_date') DateTime get receivedDate;@JsonKey(name: 'due_date') DateTime get dueDate; String get status;// 'pending' or 'paid'
@JsonKey(name: 'paid_date') DateTime? get paidDate;@JsonKey(name: 'receipt_image') String get receiptImage; String get notes;@JsonKey(name: 'is_received') bool get isReceived;@JsonKey(name: 'received_at') DateTime? get receivedAt; List<POBillItemModel> get items;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of POBillModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POBillModelCopyWith<POBillModel> get copyWith => _$POBillModelCopyWithImpl<POBillModel>(this as POBillModel, _$identity);

  /// Serializes this POBillModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POBillModel&&(identical(other.id, id) || other.id == id)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.vendorName, vendorName) || other.vendorName == vendorName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.receivedDate, receivedDate) || other.receivedDate == receivedDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.paidDate, paidDate) || other.paidDate == paidDate)&&(identical(other.receiptImage, receiptImage) || other.receiptImage == receiptImage)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isReceived, isReceived) || other.isReceived == isReceived)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,invoiceNumber,vendorName,amount,receivedDate,dueDate,status,paidDate,receiptImage,notes,isReceived,receivedAt,const DeepCollectionEquality().hash(items),createdAt,updatedAt);

@override
String toString() {
  return 'POBillModel(id: $id, invoiceNumber: $invoiceNumber, vendorName: $vendorName, amount: $amount, receivedDate: $receivedDate, dueDate: $dueDate, status: $status, paidDate: $paidDate, receiptImage: $receiptImage, notes: $notes, isReceived: $isReceived, receivedAt: $receivedAt, items: $items, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $POBillModelCopyWith<$Res>  {
  factory $POBillModelCopyWith(POBillModel value, $Res Function(POBillModel) _then) = _$POBillModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'invoice_number') String invoiceNumber,@JsonKey(name: 'vendor_name') String vendorName, double amount,@JsonKey(name: 'received_date') DateTime receivedDate,@JsonKey(name: 'due_date') DateTime dueDate, String status,@JsonKey(name: 'paid_date') DateTime? paidDate,@JsonKey(name: 'receipt_image') String receiptImage, String notes,@JsonKey(name: 'is_received') bool isReceived,@JsonKey(name: 'received_at') DateTime? receivedAt, List<POBillItemModel> items,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$POBillModelCopyWithImpl<$Res>
    implements $POBillModelCopyWith<$Res> {
  _$POBillModelCopyWithImpl(this._self, this._then);

  final POBillModel _self;
  final $Res Function(POBillModel) _then;

/// Create a copy of POBillModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? invoiceNumber = null,Object? vendorName = null,Object? amount = null,Object? receivedDate = null,Object? dueDate = null,Object? status = null,Object? paidDate = freezed,Object? receiptImage = null,Object? notes = null,Object? isReceived = null,Object? receivedAt = freezed,Object? items = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,vendorName: null == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,receivedDate: null == receivedDate ? _self.receivedDate : receivedDate // ignore: cast_nullable_to_non_nullable
as DateTime,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptImage: null == receiptImage ? _self.receiptImage : receiptImage // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,isReceived: null == isReceived ? _self.isReceived : isReceived // ignore: cast_nullable_to_non_nullable
as bool,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<POBillItemModel>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [POBillModel].
extension POBillModelPatterns on POBillModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POBillModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POBillModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POBillModel value)  $default,){
final _that = this;
switch (_that) {
case _POBillModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POBillModel value)?  $default,){
final _that = this;
switch (_that) {
case _POBillModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'invoice_number')  String invoiceNumber, @JsonKey(name: 'vendor_name')  String vendorName,  double amount, @JsonKey(name: 'received_date')  DateTime receivedDate, @JsonKey(name: 'due_date')  DateTime dueDate,  String status, @JsonKey(name: 'paid_date')  DateTime? paidDate, @JsonKey(name: 'receipt_image')  String receiptImage,  String notes, @JsonKey(name: 'is_received')  bool isReceived, @JsonKey(name: 'received_at')  DateTime? receivedAt,  List<POBillItemModel> items, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POBillModel() when $default != null:
return $default(_that.id,_that.invoiceNumber,_that.vendorName,_that.amount,_that.receivedDate,_that.dueDate,_that.status,_that.paidDate,_that.receiptImage,_that.notes,_that.isReceived,_that.receivedAt,_that.items,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'invoice_number')  String invoiceNumber, @JsonKey(name: 'vendor_name')  String vendorName,  double amount, @JsonKey(name: 'received_date')  DateTime receivedDate, @JsonKey(name: 'due_date')  DateTime dueDate,  String status, @JsonKey(name: 'paid_date')  DateTime? paidDate, @JsonKey(name: 'receipt_image')  String receiptImage,  String notes, @JsonKey(name: 'is_received')  bool isReceived, @JsonKey(name: 'received_at')  DateTime? receivedAt,  List<POBillItemModel> items, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _POBillModel():
return $default(_that.id,_that.invoiceNumber,_that.vendorName,_that.amount,_that.receivedDate,_that.dueDate,_that.status,_that.paidDate,_that.receiptImage,_that.notes,_that.isReceived,_that.receivedAt,_that.items,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'invoice_number')  String invoiceNumber, @JsonKey(name: 'vendor_name')  String vendorName,  double amount, @JsonKey(name: 'received_date')  DateTime receivedDate, @JsonKey(name: 'due_date')  DateTime dueDate,  String status, @JsonKey(name: 'paid_date')  DateTime? paidDate, @JsonKey(name: 'receipt_image')  String receiptImage,  String notes, @JsonKey(name: 'is_received')  bool isReceived, @JsonKey(name: 'received_at')  DateTime? receivedAt,  List<POBillItemModel> items, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _POBillModel() when $default != null:
return $default(_that.id,_that.invoiceNumber,_that.vendorName,_that.amount,_that.receivedDate,_that.dueDate,_that.status,_that.paidDate,_that.receiptImage,_that.notes,_that.isReceived,_that.receivedAt,_that.items,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POBillModel implements POBillModel {
  const _POBillModel({this.id, @JsonKey(name: 'invoice_number') required this.invoiceNumber, @JsonKey(name: 'vendor_name') required this.vendorName, required this.amount, @JsonKey(name: 'received_date') required this.receivedDate, @JsonKey(name: 'due_date') required this.dueDate, this.status = 'pending', @JsonKey(name: 'paid_date') this.paidDate, @JsonKey(name: 'receipt_image') this.receiptImage = '', this.notes = '', @JsonKey(name: 'is_received') this.isReceived = false, @JsonKey(name: 'received_at') this.receivedAt, final  List<POBillItemModel> items = const [], @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _items = items;
  factory _POBillModel.fromJson(Map<String, dynamic> json) => _$POBillModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'invoice_number') final  String invoiceNumber;
@override@JsonKey(name: 'vendor_name') final  String vendorName;
@override final  double amount;
@override@JsonKey(name: 'received_date') final  DateTime receivedDate;
@override@JsonKey(name: 'due_date') final  DateTime dueDate;
@override@JsonKey() final  String status;
// 'pending' or 'paid'
@override@JsonKey(name: 'paid_date') final  DateTime? paidDate;
@override@JsonKey(name: 'receipt_image') final  String receiptImage;
@override@JsonKey() final  String notes;
@override@JsonKey(name: 'is_received') final  bool isReceived;
@override@JsonKey(name: 'received_at') final  DateTime? receivedAt;
 final  List<POBillItemModel> _items;
@override@JsonKey() List<POBillItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of POBillModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POBillModelCopyWith<_POBillModel> get copyWith => __$POBillModelCopyWithImpl<_POBillModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POBillModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _POBillModel&&(identical(other.id, id) || other.id == id)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.vendorName, vendorName) || other.vendorName == vendorName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.receivedDate, receivedDate) || other.receivedDate == receivedDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.paidDate, paidDate) || other.paidDate == paidDate)&&(identical(other.receiptImage, receiptImage) || other.receiptImage == receiptImage)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isReceived, isReceived) || other.isReceived == isReceived)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,invoiceNumber,vendorName,amount,receivedDate,dueDate,status,paidDate,receiptImage,notes,isReceived,receivedAt,const DeepCollectionEquality().hash(_items),createdAt,updatedAt);

@override
String toString() {
  return 'POBillModel(id: $id, invoiceNumber: $invoiceNumber, vendorName: $vendorName, amount: $amount, receivedDate: $receivedDate, dueDate: $dueDate, status: $status, paidDate: $paidDate, receiptImage: $receiptImage, notes: $notes, isReceived: $isReceived, receivedAt: $receivedAt, items: $items, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$POBillModelCopyWith<$Res> implements $POBillModelCopyWith<$Res> {
  factory _$POBillModelCopyWith(_POBillModel value, $Res Function(_POBillModel) _then) = __$POBillModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'invoice_number') String invoiceNumber,@JsonKey(name: 'vendor_name') String vendorName, double amount,@JsonKey(name: 'received_date') DateTime receivedDate,@JsonKey(name: 'due_date') DateTime dueDate, String status,@JsonKey(name: 'paid_date') DateTime? paidDate,@JsonKey(name: 'receipt_image') String receiptImage, String notes,@JsonKey(name: 'is_received') bool isReceived,@JsonKey(name: 'received_at') DateTime? receivedAt, List<POBillItemModel> items,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$POBillModelCopyWithImpl<$Res>
    implements _$POBillModelCopyWith<$Res> {
  __$POBillModelCopyWithImpl(this._self, this._then);

  final _POBillModel _self;
  final $Res Function(_POBillModel) _then;

/// Create a copy of POBillModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? invoiceNumber = null,Object? vendorName = null,Object? amount = null,Object? receivedDate = null,Object? dueDate = null,Object? status = null,Object? paidDate = freezed,Object? receiptImage = null,Object? notes = null,Object? isReceived = null,Object? receivedAt = freezed,Object? items = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_POBillModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,vendorName: null == vendorName ? _self.vendorName : vendorName // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,receivedDate: null == receivedDate ? _self.receivedDate : receivedDate // ignore: cast_nullable_to_non_nullable
as DateTime,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paidDate: freezed == paidDate ? _self.paidDate : paidDate // ignore: cast_nullable_to_non_nullable
as DateTime?,receiptImage: null == receiptImage ? _self.receiptImage : receiptImage // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,isReceived: null == isReceived ? _self.isReceived : isReceived // ignore: cast_nullable_to_non_nullable
as bool,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<POBillItemModel>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
