import 'package:dio/dio.dart';

sealed class AppFailure {
  final String userMessage;
  final String? debugMessage;

  const AppFailure({required this.userMessage, this.debugMessage});

  factory AppFailure.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutFailure(
          userMessage:
              'Connection timed out. Please check your internet connection.',
          debugMessage: e.message,
        );
      case DioExceptionType.connectionError:
        return NetworkFailure(
          userMessage:
              'Connection failed. Please check your internet connection.',
          debugMessage: e.message,
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return UnauthorizedFailure(
            userMessage: 'Session has expired. Please sign in again.',
            debugMessage: e.message,
          );
        } else if (statusCode == 400 || statusCode == 422) {
          final data = e.response?.data;
          String? msg;
          if (data is Map<String, dynamic> && data['message'] != null) {
            msg = data['message'].toString();
          }
          return ValidationFailure(
            userMessage: msg ?? 'The data you entered is invalid.',
            debugMessage: e.message,
          );
        } else if (statusCode == 429) {
          Duration? retryAfter;
          final header = e.response?.headers.value('retry-after');
          if (header != null) {
            final seconds = int.tryParse(header);
            if (seconds != null) {
              retryAfter = Duration(seconds: seconds);
            }
          }
          return RateLimitFailure(
            userMessage: 'Too many requests. Please try again later.',
            retryAfter: retryAfter,
            debugMessage: e.message,
          );
        } else if (statusCode == 403) {
          final data = e.response?.data;
          String? msg;
          String? code;
          if (data is Map<String, dynamic>) {
            msg = data['error']?.toString() ?? data['message']?.toString();
            code = data['code']?.toString();
          }
          if (code == 'ITEM_LIMIT_REACHED' || code == 'UPGRADE_REQUIRED') {
            return UpgradeRequiredFailure(
              userMessage: msg ?? 'Fitur ini memerlukan upgrade paket Pro.',
              code: code,
              debugMessage: e.message,
            );
          }
          return ForbiddenFailure(
            userMessage: msg ?? 'Anda tidak memiliki izin untuk tindakan ini.',
            debugMessage: e.message,
          );
        } else if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            userMessage: 'Server encountered an error. Please try again later.',
            debugMessage: e.message,
          );
        }
        return UnknownFailure(
          userMessage: 'An unexpected error occurred.',
          debugMessage: e.message,
        );
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          userMessage: 'Insecure network certificate.',
          debugMessage: e.message,
        );
      case DioExceptionType.cancel:
        return UnknownFailure(
          userMessage: 'Request was cancelled.',
          debugMessage: e.message,
        );
      case DioExceptionType.unknown:
      default:
        return UnknownFailure(
          userMessage: 'An unexpected error occurred.',
          debugMessage: e.message,
        );
    }
  }
}

class NetworkFailure extends AppFailure {
  const NetworkFailure({required super.userMessage, super.debugMessage});
}

class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({required super.userMessage, super.debugMessage});
}

class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({required super.userMessage, super.debugMessage});
}

class UpgradeRequiredFailure extends AppFailure {
  final String? code;
  final String? feature;

  const UpgradeRequiredFailure({
    required super.userMessage,
    this.code,
    this.feature,
    super.debugMessage,
  });
}

class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.userMessage, super.debugMessage});
}

class ServerFailure extends AppFailure {
  const ServerFailure({required super.userMessage, super.debugMessage});
}

class TimeoutFailure extends AppFailure {
  const TimeoutFailure({required super.userMessage, super.debugMessage});
}

class RateLimitFailure extends AppFailure {
  final Duration? retryAfter;

  const RateLimitFailure({
    required super.userMessage,
    this.retryAfter,
    super.debugMessage,
  });
}

class UnknownFailure extends AppFailure {
  const UnknownFailure({required super.userMessage, super.debugMessage});
}
