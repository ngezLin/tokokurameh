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
          userMessage: 'Waktu tunggu habis, periksa koneksi internet Anda.',
          debugMessage: e.message,
        );
      case DioExceptionType.connectionError:
        return NetworkFailure(
          userMessage: 'Koneksi terputus, periksa koneksi internet Anda.',
          debugMessage: e.message,
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return UnauthorizedFailure(
            userMessage: 'Sesi telah berakhir, silakan login kembali.',
            debugMessage: e.message,
          );
        } else if (statusCode == 400 || statusCode == 422) {
          final data = e.response?.data;
          String? msg;
          if (data is Map<String, dynamic> && data['message'] != null) {
            msg = data['message'].toString();
          }
          return ValidationFailure(
            userMessage: msg ?? 'Data yang Anda masukkan tidak valid.',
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
            userMessage: 'Terlalu banyak permintaan. Silakan coba lagi nanti.',
            retryAfter: retryAfter,
            debugMessage: e.message,
          );
        } else if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            userMessage: 'Server sedang bermasalah, coba lagi nanti.',
            debugMessage: e.message,
          );
        }
        return UnknownFailure(
          userMessage: 'Terjadi kesalahan tidak terduga.',
          debugMessage: e.message,
        );
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          userMessage: 'Koneksi tidak aman.',
          debugMessage: e.message,
        );
      case DioExceptionType.cancel:
        return UnknownFailure(
          userMessage: 'Permintaan dibatalkan.',
          debugMessage: e.message,
        );
      case DioExceptionType.unknown:
      default:
        return UnknownFailure(
          userMessage: 'Terjadi kesalahan tidak terduga.',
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
