class PrintJobModel {
  final int id;
  final String? jobUuid;
  final String receiptData;
  final String status; // pending, printing, completed, failed
  final int retryCount;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? lastError;

  PrintJobModel({
    required this.id,
    this.jobUuid,
    required this.receiptData,
    required this.status,
    required this.retryCount,
    required this.createdAt,
    this.completedAt,
    this.lastError,
  });

  factory PrintJobModel.fromMap(Map<String, dynamic> map) {
    return PrintJobModel(
      id: map['id'] as int,
      jobUuid: map['job_uuid'] as String?,
      receiptData: map['receipt_data'] as String,
      status: map['status'] as String,
      retryCount: map['retry_count'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      lastError: map['last_error'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'job_uuid': jobUuid,
      'receipt_data': receiptData,
      'status': status,
      'retry_count': retryCount,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'last_error': lastError,
    };
  }
}
