import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/subscription_model.dart';

class SubscriptionState {
  final bool isLoading;
  final String? error;
  final SubscriptionStatusResponse? status;

  const SubscriptionState({
    this.isLoading = false,
    this.error,
    this.status,
  });

  SubscriptionState copyWith({
    bool? isLoading,
    String? error,
    SubscriptionStatusResponse? status,
  }) {
    return SubscriptionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      status: status ?? this.status,
    );
  }
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  final Ref ref;

  SubscriptionNotifier(this.ref) : super(const SubscriptionState()) {
    fetchStatus();
  }

  Future<void> fetchStatus() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/subscription/status');
      final data = SubscriptionStatusResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      state = state.copyWith(isLoading: false, status: data);
    } catch (e) {
      String errorMessage = 'Gagal memuat status langganan';
      if (e is DioException && e.response?.data is Map) {
        final serverErr = e.response?.data['error'];
        if (serverErr != null) errorMessage = serverErr.toString();
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
    }
  }
}

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  return SubscriptionNotifier(ref);
});
