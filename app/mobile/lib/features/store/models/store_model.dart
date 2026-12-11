class StoreModel {
  final int id;
  final String name;
  final String? address;
  final String? phone;
  final bool isCashSessionEnabled;
  final bool isActive;

  const StoreModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.isCashSessionEnabled = true,
    this.isActive = true,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? 'Unnamed Store',
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isCashSessionEnabled: json['is_cash_session_enabled'] as bool? ?? true,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      'is_cash_session_enabled': isCashSessionEnabled,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
