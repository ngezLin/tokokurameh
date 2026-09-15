// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemModel {

 int get id; String get name; String? get sku; String? get description; int get stock;@JsonKey(name: 'is_stock_managed') bool get isStockManaged;@JsonKey(name: 'buy_price') double? get buyPrice; double get price;@JsonKey(name: 'image_url') String? get imageUrl;
/// Create a copy of ItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemModelCopyWith<ItemModel> get copyWith => _$ItemModelCopyWithImpl<ItemModel>(this as ItemModel, _$identity);

  /// Serializes this ItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.description, description) || other.description == description)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.isStockManaged, isStockManaged) || other.isStockManaged == isStockManaged)&&(identical(other.buyPrice, buyPrice) || other.buyPrice == buyPrice)&&(identical(other.price, price) || other.price == price)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,sku,description,stock,isStockManaged,buyPrice,price,imageUrl);

@override
String toString() {
  return 'ItemModel(id: $id, name: $name, sku: $sku, description: $description, stock: $stock, isStockManaged: $isStockManaged, buyPrice: $buyPrice, price: $price, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $ItemModelCopyWith<$Res>  {
  factory $ItemModelCopyWith(ItemModel value, $Res Function(ItemModel) _then) = _$ItemModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? sku, String? description, int stock,@JsonKey(name: 'is_stock_managed') bool isStockManaged,@JsonKey(name: 'buy_price') double? buyPrice, double price,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class _$ItemModelCopyWithImpl<$Res>
    implements $ItemModelCopyWith<$Res> {
  _$ItemModelCopyWithImpl(this._self, this._then);

  final ItemModel _self;
  final $Res Function(ItemModel) _then;

/// Create a copy of ItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? sku = freezed,Object? description = freezed,Object? stock = null,Object? isStockManaged = null,Object? buyPrice = freezed,Object? price = null,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,isStockManaged: null == isStockManaged ? _self.isStockManaged : isStockManaged // ignore: cast_nullable_to_non_nullable
as bool,buyPrice: freezed == buyPrice ? _self.buyPrice : buyPrice // ignore: cast_nullable_to_non_nullable
as double?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemModel].
extension ItemModelPatterns on ItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemModel value)  $default,){
final _that = this;
switch (_that) {
case _ItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _ItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? sku,  String? description,  int stock, @JsonKey(name: 'is_stock_managed')  bool isStockManaged, @JsonKey(name: 'buy_price')  double? buyPrice,  double price, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemModel() when $default != null:
return $default(_that.id,_that.name,_that.sku,_that.description,_that.stock,_that.isStockManaged,_that.buyPrice,_that.price,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? sku,  String? description,  int stock, @JsonKey(name: 'is_stock_managed')  bool isStockManaged, @JsonKey(name: 'buy_price')  double? buyPrice,  double price, @JsonKey(name: 'image_url')  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _ItemModel():
return $default(_that.id,_that.name,_that.sku,_that.description,_that.stock,_that.isStockManaged,_that.buyPrice,_that.price,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? sku,  String? description,  int stock, @JsonKey(name: 'is_stock_managed')  bool isStockManaged, @JsonKey(name: 'buy_price')  double? buyPrice,  double price, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _ItemModel() when $default != null:
return $default(_that.id,_that.name,_that.sku,_that.description,_that.stock,_that.isStockManaged,_that.buyPrice,_that.price,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItemModel implements ItemModel {
  const _ItemModel({required this.id, required this.name, this.sku, this.description, this.stock = 0, @JsonKey(name: 'is_stock_managed') this.isStockManaged = true, @JsonKey(name: 'buy_price') this.buyPrice, required this.price, @JsonKey(name: 'image_url') this.imageUrl});
  factory _ItemModel.fromJson(Map<String, dynamic> json) => _$ItemModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? sku;
@override final  String? description;
@override@JsonKey() final  int stock;
@override@JsonKey(name: 'is_stock_managed') final  bool isStockManaged;
@override@JsonKey(name: 'buy_price') final  double? buyPrice;
@override final  double price;
@override@JsonKey(name: 'image_url') final  String? imageUrl;

/// Create a copy of ItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemModelCopyWith<_ItemModel> get copyWith => __$ItemModelCopyWithImpl<_ItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.description, description) || other.description == description)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.isStockManaged, isStockManaged) || other.isStockManaged == isStockManaged)&&(identical(other.buyPrice, buyPrice) || other.buyPrice == buyPrice)&&(identical(other.price, price) || other.price == price)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,sku,description,stock,isStockManaged,buyPrice,price,imageUrl);

@override
String toString() {
  return 'ItemModel(id: $id, name: $name, sku: $sku, description: $description, stock: $stock, isStockManaged: $isStockManaged, buyPrice: $buyPrice, price: $price, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$ItemModelCopyWith<$Res> implements $ItemModelCopyWith<$Res> {
  factory _$ItemModelCopyWith(_ItemModel value, $Res Function(_ItemModel) _then) = __$ItemModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? sku, String? description, int stock,@JsonKey(name: 'is_stock_managed') bool isStockManaged,@JsonKey(name: 'buy_price') double? buyPrice, double price,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class __$ItemModelCopyWithImpl<$Res>
    implements _$ItemModelCopyWith<$Res> {
  __$ItemModelCopyWithImpl(this._self, this._then);

  final _ItemModel _self;
  final $Res Function(_ItemModel) _then;

/// Create a copy of ItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? sku = freezed,Object? description = freezed,Object? stock = null,Object? isStockManaged = null,Object? buyPrice = freezed,Object? price = null,Object? imageUrl = freezed,}) {
  return _then(_ItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,isStockManaged: null == isStockManaged ? _self.isStockManaged : isStockManaged // ignore: cast_nullable_to_non_nullable
as bool,buyPrice: freezed == buyPrice ? _self.buyPrice : buyPrice // ignore: cast_nullable_to_non_nullable
as double?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CartItem {

 ItemModel get item; int get quantity; double? get customPrice;
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemCopyWith<CartItem> get copyWith => _$CartItemCopyWithImpl<CartItem>(this as CartItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItem&&(identical(other.item, item) || other.item == item)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.customPrice, customPrice) || other.customPrice == customPrice));
}


@override
int get hashCode => Object.hash(runtimeType,item,quantity,customPrice);

@override
String toString() {
  return 'CartItem(item: $item, quantity: $quantity, customPrice: $customPrice)';
}


}

/// @nodoc
abstract mixin class $CartItemCopyWith<$Res>  {
  factory $CartItemCopyWith(CartItem value, $Res Function(CartItem) _then) = _$CartItemCopyWithImpl;
@useResult
$Res call({
 ItemModel item, int quantity, double? customPrice
});


$ItemModelCopyWith<$Res> get item;

}
/// @nodoc
class _$CartItemCopyWithImpl<$Res>
    implements $CartItemCopyWith<$Res> {
  _$CartItemCopyWithImpl(this._self, this._then);

  final CartItem _self;
  final $Res Function(CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? quantity = null,Object? customPrice = freezed,}) {
  return _then(_self.copyWith(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemModel,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,customPrice: freezed == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemModelCopyWith<$Res> get item {
  
  return $ItemModelCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [CartItem].
extension CartItemPatterns on CartItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartItem value)  $default,){
final _that = this;
switch (_that) {
case _CartItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartItem value)?  $default,){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ItemModel item,  int quantity,  double? customPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.item,_that.quantity,_that.customPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ItemModel item,  int quantity,  double? customPrice)  $default,) {final _that = this;
switch (_that) {
case _CartItem():
return $default(_that.item,_that.quantity,_that.customPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ItemModel item,  int quantity,  double? customPrice)?  $default,) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.item,_that.quantity,_that.customPrice);case _:
  return null;

}
}

}

/// @nodoc


class _CartItem extends CartItem {
  const _CartItem({required this.item, this.quantity = 1, this.customPrice}): super._();
  

@override final  ItemModel item;
@override@JsonKey() final  int quantity;
@override final  double? customPrice;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartItemCopyWith<_CartItem> get copyWith => __$CartItemCopyWithImpl<_CartItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartItem&&(identical(other.item, item) || other.item == item)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.customPrice, customPrice) || other.customPrice == customPrice));
}


@override
int get hashCode => Object.hash(runtimeType,item,quantity,customPrice);

@override
String toString() {
  return 'CartItem(item: $item, quantity: $quantity, customPrice: $customPrice)';
}


}

/// @nodoc
abstract mixin class _$CartItemCopyWith<$Res> implements $CartItemCopyWith<$Res> {
  factory _$CartItemCopyWith(_CartItem value, $Res Function(_CartItem) _then) = __$CartItemCopyWithImpl;
@override @useResult
$Res call({
 ItemModel item, int quantity, double? customPrice
});


@override $ItemModelCopyWith<$Res> get item;

}
/// @nodoc
class __$CartItemCopyWithImpl<$Res>
    implements _$CartItemCopyWith<$Res> {
  __$CartItemCopyWithImpl(this._self, this._then);

  final _CartItem _self;
  final $Res Function(_CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? quantity = null,Object? customPrice = freezed,}) {
  return _then(_CartItem(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as ItemModel,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,customPrice: freezed == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemModelCopyWith<$Res> get item {
  
  return $ItemModelCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// @nodoc
mixin _$TransactionItemInput {

@JsonKey(name: 'item_id') int get itemId; int get quantity; double? get customPrice;
/// Create a copy of TransactionItemInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionItemInputCopyWith<TransactionItemInput> get copyWith => _$TransactionItemInputCopyWithImpl<TransactionItemInput>(this as TransactionItemInput, _$identity);

  /// Serializes this TransactionItemInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionItemInput&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.customPrice, customPrice) || other.customPrice == customPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,quantity,customPrice);

@override
String toString() {
  return 'TransactionItemInput(itemId: $itemId, quantity: $quantity, customPrice: $customPrice)';
}


}

/// @nodoc
abstract mixin class $TransactionItemInputCopyWith<$Res>  {
  factory $TransactionItemInputCopyWith(TransactionItemInput value, $Res Function(TransactionItemInput) _then) = _$TransactionItemInputCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'item_id') int itemId, int quantity, double? customPrice
});




}
/// @nodoc
class _$TransactionItemInputCopyWithImpl<$Res>
    implements $TransactionItemInputCopyWith<$Res> {
  _$TransactionItemInputCopyWithImpl(this._self, this._then);

  final TransactionItemInput _self;
  final $Res Function(TransactionItemInput) _then;

/// Create a copy of TransactionItemInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? quantity = null,Object? customPrice = freezed,}) {
  return _then(_self.copyWith(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,customPrice: freezed == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionItemInput].
extension TransactionItemInputPatterns on TransactionItemInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionItemInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionItemInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionItemInput value)  $default,){
final _that = this;
switch (_that) {
case _TransactionItemInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionItemInput value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionItemInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'item_id')  int itemId,  int quantity,  double? customPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionItemInput() when $default != null:
return $default(_that.itemId,_that.quantity,_that.customPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'item_id')  int itemId,  int quantity,  double? customPrice)  $default,) {final _that = this;
switch (_that) {
case _TransactionItemInput():
return $default(_that.itemId,_that.quantity,_that.customPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'item_id')  int itemId,  int quantity,  double? customPrice)?  $default,) {final _that = this;
switch (_that) {
case _TransactionItemInput() when $default != null:
return $default(_that.itemId,_that.quantity,_that.customPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionItemInput implements TransactionItemInput {
  const _TransactionItemInput({@JsonKey(name: 'item_id') required this.itemId, required this.quantity, this.customPrice});
  factory _TransactionItemInput.fromJson(Map<String, dynamic> json) => _$TransactionItemInputFromJson(json);

@override@JsonKey(name: 'item_id') final  int itemId;
@override final  int quantity;
@override final  double? customPrice;

/// Create a copy of TransactionItemInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionItemInputCopyWith<_TransactionItemInput> get copyWith => __$TransactionItemInputCopyWithImpl<_TransactionItemInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionItemInputToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionItemInput&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.customPrice, customPrice) || other.customPrice == customPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,quantity,customPrice);

@override
String toString() {
  return 'TransactionItemInput(itemId: $itemId, quantity: $quantity, customPrice: $customPrice)';
}


}

/// @nodoc
abstract mixin class _$TransactionItemInputCopyWith<$Res> implements $TransactionItemInputCopyWith<$Res> {
  factory _$TransactionItemInputCopyWith(_TransactionItemInput value, $Res Function(_TransactionItemInput) _then) = __$TransactionItemInputCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'item_id') int itemId, int quantity, double? customPrice
});




}
/// @nodoc
class __$TransactionItemInputCopyWithImpl<$Res>
    implements _$TransactionItemInputCopyWith<$Res> {
  __$TransactionItemInputCopyWithImpl(this._self, this._then);

  final _TransactionItemInput _self;
  final $Res Function(_TransactionItemInput) _then;

/// Create a copy of TransactionItemInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? quantity = null,Object? customPrice = freezed,}) {
  return _then(_TransactionItemInput(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,customPrice: freezed == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$CreateTransactionInput {

 int? get id; String get status; double? get paymentAmount; String? get paymentType; String? get note;@JsonKey(name: 'transaction_type') String? get transactionType; double? get discount; List<TransactionItemInput> get items;
/// Create a copy of CreateTransactionInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTransactionInputCopyWith<CreateTransactionInput> get copyWith => _$CreateTransactionInputCopyWithImpl<CreateTransactionInput>(this as CreateTransactionInput, _$identity);

  /// Serializes this CreateTransactionInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTransactionInput&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentAmount, paymentAmount) || other.paymentAmount == paymentAmount)&&(identical(other.paymentType, paymentType) || other.paymentType == paymentType)&&(identical(other.note, note) || other.note == note)&&(identical(other.transactionType, transactionType) || other.transactionType == transactionType)&&(identical(other.discount, discount) || other.discount == discount)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,paymentAmount,paymentType,note,transactionType,discount,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'CreateTransactionInput(id: $id, status: $status, paymentAmount: $paymentAmount, paymentType: $paymentType, note: $note, transactionType: $transactionType, discount: $discount, items: $items)';
}


}

/// @nodoc
abstract mixin class $CreateTransactionInputCopyWith<$Res>  {
  factory $CreateTransactionInputCopyWith(CreateTransactionInput value, $Res Function(CreateTransactionInput) _then) = _$CreateTransactionInputCopyWithImpl;
@useResult
$Res call({
 int? id, String status, double? paymentAmount, String? paymentType, String? note,@JsonKey(name: 'transaction_type') String? transactionType, double? discount, List<TransactionItemInput> items
});




}
/// @nodoc
class _$CreateTransactionInputCopyWithImpl<$Res>
    implements $CreateTransactionInputCopyWith<$Res> {
  _$CreateTransactionInputCopyWithImpl(this._self, this._then);

  final CreateTransactionInput _self;
  final $Res Function(CreateTransactionInput) _then;

/// Create a copy of CreateTransactionInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? status = null,Object? paymentAmount = freezed,Object? paymentType = freezed,Object? note = freezed,Object? transactionType = freezed,Object? discount = freezed,Object? items = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentAmount: freezed == paymentAmount ? _self.paymentAmount : paymentAmount // ignore: cast_nullable_to_non_nullable
as double?,paymentType: freezed == paymentType ? _self.paymentType : paymentType // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transactionType: freezed == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as String?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TransactionItemInput>,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateTransactionInput].
extension CreateTransactionInputPatterns on CreateTransactionInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateTransactionInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateTransactionInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateTransactionInput value)  $default,){
final _that = this;
switch (_that) {
case _CreateTransactionInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateTransactionInput value)?  $default,){
final _that = this;
switch (_that) {
case _CreateTransactionInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String status,  double? paymentAmount,  String? paymentType,  String? note, @JsonKey(name: 'transaction_type')  String? transactionType,  double? discount,  List<TransactionItemInput> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateTransactionInput() when $default != null:
return $default(_that.id,_that.status,_that.paymentAmount,_that.paymentType,_that.note,_that.transactionType,_that.discount,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String status,  double? paymentAmount,  String? paymentType,  String? note, @JsonKey(name: 'transaction_type')  String? transactionType,  double? discount,  List<TransactionItemInput> items)  $default,) {final _that = this;
switch (_that) {
case _CreateTransactionInput():
return $default(_that.id,_that.status,_that.paymentAmount,_that.paymentType,_that.note,_that.transactionType,_that.discount,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String status,  double? paymentAmount,  String? paymentType,  String? note, @JsonKey(name: 'transaction_type')  String? transactionType,  double? discount,  List<TransactionItemInput> items)?  $default,) {final _that = this;
switch (_that) {
case _CreateTransactionInput() when $default != null:
return $default(_that.id,_that.status,_that.paymentAmount,_that.paymentType,_that.note,_that.transactionType,_that.discount,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateTransactionInput implements CreateTransactionInput {
  const _CreateTransactionInput({this.id, required this.status, this.paymentAmount, this.paymentType, this.note, @JsonKey(name: 'transaction_type') this.transactionType, this.discount, required final  List<TransactionItemInput> items}): _items = items;
  factory _CreateTransactionInput.fromJson(Map<String, dynamic> json) => _$CreateTransactionInputFromJson(json);

@override final  int? id;
@override final  String status;
@override final  double? paymentAmount;
@override final  String? paymentType;
@override final  String? note;
@override@JsonKey(name: 'transaction_type') final  String? transactionType;
@override final  double? discount;
 final  List<TransactionItemInput> _items;
@override List<TransactionItemInput> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of CreateTransactionInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTransactionInputCopyWith<_CreateTransactionInput> get copyWith => __$CreateTransactionInputCopyWithImpl<_CreateTransactionInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTransactionInputToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTransactionInput&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentAmount, paymentAmount) || other.paymentAmount == paymentAmount)&&(identical(other.paymentType, paymentType) || other.paymentType == paymentType)&&(identical(other.note, note) || other.note == note)&&(identical(other.transactionType, transactionType) || other.transactionType == transactionType)&&(identical(other.discount, discount) || other.discount == discount)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,paymentAmount,paymentType,note,transactionType,discount,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'CreateTransactionInput(id: $id, status: $status, paymentAmount: $paymentAmount, paymentType: $paymentType, note: $note, transactionType: $transactionType, discount: $discount, items: $items)';
}


}

/// @nodoc
abstract mixin class _$CreateTransactionInputCopyWith<$Res> implements $CreateTransactionInputCopyWith<$Res> {
  factory _$CreateTransactionInputCopyWith(_CreateTransactionInput value, $Res Function(_CreateTransactionInput) _then) = __$CreateTransactionInputCopyWithImpl;
@override @useResult
$Res call({
 int? id, String status, double? paymentAmount, String? paymentType, String? note,@JsonKey(name: 'transaction_type') String? transactionType, double? discount, List<TransactionItemInput> items
});




}
/// @nodoc
class __$CreateTransactionInputCopyWithImpl<$Res>
    implements _$CreateTransactionInputCopyWith<$Res> {
  __$CreateTransactionInputCopyWithImpl(this._self, this._then);

  final _CreateTransactionInput _self;
  final $Res Function(_CreateTransactionInput) _then;

/// Create a copy of CreateTransactionInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? status = null,Object? paymentAmount = freezed,Object? paymentType = freezed,Object? note = freezed,Object? transactionType = freezed,Object? discount = freezed,Object? items = null,}) {
  return _then(_CreateTransactionInput(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,paymentAmount: freezed == paymentAmount ? _self.paymentAmount : paymentAmount // ignore: cast_nullable_to_non_nullable
as double?,paymentType: freezed == paymentType ? _self.paymentType : paymentType // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transactionType: freezed == transactionType ? _self.transactionType : transactionType // ignore: cast_nullable_to_non_nullable
as String?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TransactionItemInput>,
  ));
}


}

// dart format on
