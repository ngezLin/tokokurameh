import 'print_job.dart';

class PrintQueueRepository {
  final List<PrintJobModel> _jobs = [];
  int _nextId = 1;

  PrintQueueRepository();

  Future<int> enqueueJob(String receiptData, {String? jobUuid}) async {
    final id = _nextId++;
    _jobs.add(
      PrintJobModel(
        id: id,
        jobUuid: jobUuid ?? DateTime.now().millisecondsSinceEpoch.toString(),
        receiptData: receiptData,
        status: 'pending',
        retryCount: 0,
        createdAt: DateTime.now(),
      ),
    );
    return id;
  }

  Future<List<PrintJobModel>> getPendingJobs() async {
    return _jobs
        .where((j) => j.status == 'pending' || j.status == 'printing')
        .toList();
  }

  Future<void> markJobPrinting(int id) async {
    final idx = _jobs.indexWhere((j) => j.id == id);
    if (idx != -1) {
      final old = _jobs[idx];
      _jobs[idx] = PrintJobModel(
        id: old.id,
        jobUuid: old.jobUuid,
        receiptData: old.receiptData,
        status: 'printing',
        retryCount: old.retryCount,
        createdAt: old.createdAt,
        completedAt: old.completedAt,
        lastError: old.lastError,
      );
    }
  }

  Future<void> markJobCompleted(int id) async {
    final idx = _jobs.indexWhere((j) => j.id == id);
    if (idx != -1) {
      final old = _jobs[idx];
      _jobs[idx] = PrintJobModel(
        id: old.id,
        jobUuid: old.jobUuid,
        receiptData: old.receiptData,
        status: 'completed',
        retryCount: old.retryCount,
        createdAt: old.createdAt,
        completedAt: DateTime.now(),
        lastError: old.lastError,
      );
    }
  }

  Future<void> markJobFailed(
    int id,
    String error, {
    bool canRetry = true,
  }) async {
    final idx = _jobs.indexWhere((j) => j.id == id);
    if (idx != -1) {
      final old = _jobs[idx];
      final newRetryCount = old.retryCount + 1;
      final status = (!canRetry || newRetryCount >= 3) ? 'failed' : 'pending';
      _jobs[idx] = PrintJobModel(
        id: old.id,
        jobUuid: old.jobUuid,
        receiptData: old.receiptData,
        status: status,
        retryCount: newRetryCount,
        createdAt: old.createdAt,
        completedAt: old.completedAt,
        lastError: error,
      );
    }
  }
}
