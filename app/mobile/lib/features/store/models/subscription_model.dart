class BankAccountInfo {
  final String bankName;
  final String accountNumber;
  final String accountHolder;

  const BankAccountInfo({
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
  });

  factory BankAccountInfo.fromJson(Map<String, dynamic> json) {
    return BankAccountInfo(
      bankName: json['bank_name'] as String? ?? '',
      accountNumber: json['account_number'] as String? ?? '',
      accountHolder: json['account_holder'] as String? ?? '',
    );
  }
}

class SubscriptionPlan {
  final String tier;
  final String name;
  final int monthlyPrice;
  final int sixMonthPrice;
  final int annualPrice;
  final int maxItems;
  final int maxUsers;
  final List<String> features;

  const SubscriptionPlan({
    required this.tier,
    required this.name,
    required this.monthlyPrice,
    required this.sixMonthPrice,
    required this.annualPrice,
    required this.maxItems,
    required this.maxUsers,
    required this.features,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      tier: json['tier'] as String? ?? 'free',
      name: json['name'] as String? ?? '',
      monthlyPrice: (json['monthly_price'] as num?)?.toInt() ?? 0,
      sixMonthPrice: (json['six_month_price'] as num?)?.toInt() ?? 0,
      annualPrice: (json['annual_price'] as num?)?.toInt() ?? 0,
      maxItems: (json['max_items'] as num?)?.toInt() ?? 100,
      maxUsers: (json['max_users'] as num?)?.toInt() ?? 3,
      features:
          (json['features'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class SubscriptionStatusResponse {
  final int storeId;
  final String storeName;
  final String tier;
  final String subscriptionStatus;
  final DateTime? subscriptionExpiresAt;
  final int daysRemaining;
  final bool isExpired;
  final int currentItemCount;
  final int maxItems;
  final int currentUserCount;
  final int maxUsers;
  final List<SubscriptionPlan> plans;
  final List<BankAccountInfo> bankAccounts;
  final String adminWhatsApp;

  const SubscriptionStatusResponse({
    required this.storeId,
    required this.storeName,
    required this.tier,
    required this.subscriptionStatus,
    this.subscriptionExpiresAt,
    required this.daysRemaining,
    required this.isExpired,
    required this.currentItemCount,
    required this.maxItems,
    required this.currentUserCount,
    required this.maxUsers,
    required this.plans,
    required this.bankAccounts,
    required this.adminWhatsApp,
  });

  bool get isPro => tier.toLowerCase() == 'pro' || tier.toLowerCase() == 'max';
  bool get isMax => tier.toLowerCase() == 'max';

  factory SubscriptionStatusResponse.fromJson(Map<String, dynamic> json) {
    DateTime? expiresAt;
    if (json['subscription_expires_at'] != null) {
      expiresAt = DateTime.tryParse(json['subscription_expires_at'].toString());
    }

    return SubscriptionStatusResponse(
      storeId: (json['store_id'] as num?)?.toInt() ?? 0,
      storeName: json['store_name'] as String? ?? '',
      tier: (json['tier'] as String?)?.toLowerCase() ?? 'free',
      subscriptionStatus: json['subscription_status'] as String? ?? 'active',
      subscriptionExpiresAt: expiresAt,
      daysRemaining: (json['days_remaining'] as num?)?.toInt() ?? 0,
      isExpired: json['is_expired'] as bool? ?? false,
      currentItemCount: (json['current_item_count'] as num?)?.toInt() ?? 0,
      maxItems: (json['max_items'] as num?)?.toInt() ?? 100,
      currentUserCount: (json['current_user_count'] as num?)?.toInt() ?? 1,
      maxUsers: (json['max_users'] as num?)?.toInt() ?? 3,
      plans:
          (json['plans'] as List<dynamic>?)
              ?.map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      bankAccounts:
          (json['bank_accounts'] as List<dynamic>?)
              ?.map((e) => BankAccountInfo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      adminWhatsApp: json['admin_whatsapp'] as String? ?? '',
    );
  }
}
