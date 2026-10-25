class StoreModel {
  final int id;
  final String name;
  final String? address;
  final String? phone;
  final bool isCashSessionEnabled;
  final String tier;
  final String subscriptionStatus;
  final DateTime? subscriptionExpiresAt;
  final int maxItems;
  final String? billingCycle;
  final String? billingNote;

  bool get isPro => (tier == 'pro' || tier == 'max') && !isSubscriptionExpired;
  bool get isMax => tier == 'max' && !isSubscriptionExpired;
  bool get isFree => !isPro;

  bool get isSubscriptionExpired {
    if (subscriptionStatus == 'expired') return true;
    if (subscriptionExpiresAt != null &&
        subscriptionExpiresAt!.isBefore(DateTime.now())) {
      return true;
    }
    return false;
  }

  String get tierDisplayName {
    switch (tier.toLowerCase()) {
      case 'max':
        return 'MAX';
      case 'pro':
        return 'PRO';
      default:
        return 'FREE';
    }
  }

  const StoreModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.isCashSessionEnabled = true,
    this.tier = 'free',
    this.subscriptionStatus = 'active',
    this.subscriptionExpiresAt,
    this.maxItems = 100,
    this.billingCycle,
    this.billingNote,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    DateTime? expiresAt;
    if (json['subscription_expires_at'] != null) {
      expiresAt = DateTime.tryParse(json['subscription_expires_at'].toString());
    }

    return StoreModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] as String? ?? 'Unnamed Store',
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isCashSessionEnabled: json['is_cash_session_enabled'] as bool? ?? true,
      tier: (json['tier'] as String?)?.toLowerCase() ?? 'free',
      subscriptionStatus:
          (json['subscription_status'] as String?)?.toLowerCase() ?? 'active',
      subscriptionExpiresAt: expiresAt,
      maxItems: json['max_items'] is int
          ? json['max_items'] as int
          : int.tryParse(json['max_items']?.toString() ?? '') ?? 100,
      billingCycle: json['billing_cycle'] as String?,
      billingNote: json['billing_note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      'is_cash_session_enabled': isCashSessionEnabled,
      'tier': tier,
      'subscription_status': subscriptionStatus,
      if (subscriptionExpiresAt != null)
        'subscription_expires_at': subscriptionExpiresAt!.toIso8601String(),
      'max_items': maxItems,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (billingNote != null) 'billing_note': billingNote,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
