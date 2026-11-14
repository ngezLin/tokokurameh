import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/dio_client.dart';

class CashSessionState {
  final Map<String, dynamic>? activeSession;
  final bool isLoading;
  final String? error;
  final bool isCashSessionEnabled;

  CashSessionState({
    this.activeSession,
    this.isLoading = false,
    this.error,
    this.isCashSessionEnabled = true,
  });

  bool get isOpen =>
      activeSession != null &&
      (activeSession!['status'] == 'open' ||
          activeSession!['Status'] == 'open');

  CashSessionState copyWith({
    Map<String, dynamic>? activeSession,
    bool clearActiveSession = false,
    bool? isLoading,
    String? error,
    bool? isCashSessionEnabled,
  }) {
    return CashSessionState(
      activeSession: clearActiveSession
          ? null
          : (activeSession ?? this.activeSession),
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isCashSessionEnabled: isCashSessionEnabled ?? this.isCashSessionEnabled,
    );
  }
}

Map<String, dynamic> _normalizeKeys(dynamic rawData) {
  if (rawData == null || rawData is! Map) {
    return {};
  }
  final Map<String, dynamic> normalized = {};
  rawData.forEach((key, value) {
    final String k = key.toString();
    String newKey = k;
    final String lowerKey = k.toLowerCase();

    if (lowerKey == 'id') {
      newKey = 'id';
    } else if (lowerKey == 'userid' || lowerKey == 'user_id')
      newKey = 'user_id';
    else if (lowerKey == 'openingcash' || lowerKey == 'opening_cash')
      newKey = 'opening_cash';
    else if (lowerKey == 'totalcashin' || lowerKey == 'total_cash_in')
      newKey = 'total_cash_in';
    else if (lowerKey == 'totalchange' || lowerKey == 'total_change')
      newKey = 'total_change';
    else if (lowerKey == 'totalrefundcash' || lowerKey == 'total_refund_cash')
      newKey = 'total_refund_cash';
    else if (lowerKey == 'expectedcash' || lowerKey == 'expected_cash')
      newKey = 'expected_cash';
    else if (lowerKey == 'closingcash' || lowerKey == 'closing_cash')
      newKey = 'closing_cash';
    else if (lowerKey == 'difference')
      newKey = 'difference';
    else if (lowerKey == 'status')
      newKey = 'status';
    else if (lowerKey == 'openedat' || lowerKey == 'opened_at')
      newKey = 'opened_at';
    else if (lowerKey == 'closedat' || lowerKey == 'closed_at')
      newKey = 'closed_at';

    normalized[newKey] = value;
  });
  return normalized;
}

class CashSessionNotifier extends StateNotifier<CashSessionState> {
  final Ref ref;
  static const _storage = FlutterSecureStorage();
  static const _cashSessionEnabledKey = 'pos_cash_session_enabled';

  CashSessionNotifier(this.ref) : super(CashSessionState()) {
    _loadSettingsAndSession();
  }

  Future<void> _loadSettingsAndSession() async {
    try {
      final saved = await _storage.read(key: _cashSessionEnabledKey);
      if (saved != null) {
        state = state.copyWith(isCashSessionEnabled: saved == 'true');
      }
    } catch (_) {}

    await checkActiveSession();
  }

  Future<void> setCashSessionEnabled(bool enabled) async {
    state = state.copyWith(isCashSessionEnabled: enabled);
    try {
      await _storage.write(
        key: _cashSessionEnabledKey,
        value: enabled.toString(),
      );
      // Also update current store setting on backend
      final dio = ref.read(dioProvider);
      await dio.put(
        '/stores/current',
        data: {'is_cash_session_enabled': enabled},
      );
    } catch (_) {}
  }

  bool _isChecking = false;

  Future<void> checkActiveSession() async {
    if (_isChecking) return;
    _isChecking = true;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);

      // Try fetching store settings to keep synchronized
      bool isEnabled = state.isCashSessionEnabled;
      try {
        final storeRes = await dio.get('/stores/current');
        if (storeRes.data != null &&
            storeRes.data['is_cash_session_enabled'] != null) {
          isEnabled = storeRes.data['is_cash_session_enabled'] == true;
          state = state.copyWith(isCashSessionEnabled: isEnabled);
          await _storage.write(
            key: _cashSessionEnabledKey,
            value: isEnabled.toString(),
          );
        }
      } catch (_) {}

      // If cash sessions are disabled for this store, skip checking
      if (!isEnabled) {
        state = state.copyWith(clearActiveSession: true, isLoading: false);
        return;
      }

      final response = await dio.get(
        '/cash-sessions/current',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      // If session exists (200 OK)
      if (response.statusCode == 200 && response.data != null) {
        state = state.copyWith(
          activeSession: _normalizeKeys(response.data),
          isLoading: false,
        );
      } else {
        state = state.copyWith(clearActiveSession: true, isLoading: false);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400 ||
          e.response?.statusCode == 404 ||
          e.response?.data?['error'] != null) {
        // Bad request / Not found - no active session
        state = state.copyWith(clearActiveSession: true, isLoading: false);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load cashier status: ${e.message}',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'A system error occurred.',
      );
    } finally {
      _isChecking = false;
    }
  }

  Future<bool> openSession(double openingCash) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/cash-sessions/open',
        data: {'opening_cash': openingCash},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        state = state.copyWith(
          activeSession: _normalizeKeys(response.data),
          isLoading: false,
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['error'] ?? 'Failed to open cashier session.';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'System error opening cashier session.',
      );
      return false;
    }
  }

  Future<Map<String, dynamic>?> closeSession(double closingCash) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/cash-sessions/close',
        data: {'closing_cash': closingCash},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final closedSession = _normalizeKeys(response.data);
        state = state.copyWith(clearActiveSession: true, isLoading: false);
        return closedSession;
      }
      state = state.copyWith(isLoading: false);
      return null;
    } on DioException catch (e) {
      final errorMsg =
          e.response?.data?['error'] ?? 'Failed to close cashier session.';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'System error closing cashier session.',
      );
      return null;
    }
  }
}

final cashSessionProvider =
    StateNotifierProvider<CashSessionNotifier, CashSessionState>((ref) {
      return CashSessionNotifier(ref);
    });

final cashSessionHistoryProvider = FutureProvider.autoDispose<List<dynamic>>((
  ref,
) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/cash-sessions/history');
  return response.data['data'] as List<dynamic>;
});
