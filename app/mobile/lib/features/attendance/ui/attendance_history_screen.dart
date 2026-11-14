import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/attendance_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../akun/providers/users_provider.dart';
import '../../../core/theme/notification_helper.dart';

class AttendanceHistoryScreen extends ConsumerStatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  ConsumerState<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState
    extends ConsumerState<AttendanceHistoryScreen> {
  String _filterStatus = 'all'; // all, present, absent, off
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  DateTime _parseDateTime(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is DateTime) return raw;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000);
    }
    return DateTime.tryParse(raw.toString()) ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(attendanceHistoryProvider);
    final auth = ref.watch(authProvider);
    final isOwnerOrAdmin = auth.role == 'owner' || auth.role == 'admin';
    final dateFormat = DateFormat('EEEE, dd MMMM yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Staff Attendance History',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(attendanceHistoryProvider),
          ),
        ],
      ),
      floatingActionButton: isOwnerOrAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _openAddEditDialog(context),
              backgroundColor: const Color(0xFF00AA5B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Add Record',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: Column(
        children: [
          // Filter & Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                // Search box
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search staff by name...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.trim().toLowerCase()),
                ),
                const SizedBox(height: 10),

                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All Records',
                        isSelected: _filterStatus == 'all',
                        onTap: () => setState(() => _filterStatus = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Present',
                        color: const Color(0xFF10B981),
                        isSelected: _filterStatus == 'present',
                        onTap: () => setState(() => _filterStatus = 'present'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Absent',
                        color: const Color(0xFFEF4444),
                        isSelected: _filterStatus == 'absent',
                        onTap: () => setState(() => _filterStatus = 'absent'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Off / Leave',
                        color: const Color(0xFFF59E0B),
                        isSelected: _filterStatus == 'off',
                        onTap: () => setState(() => _filterStatus = 'off'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // List content
          Expanded(
            child: historyAsync.when(
              data: (logs) {
                final filtered = logs.where((item) {
                  final log = Map<String, dynamic>.from(item as Map);
                  final userObj = log['user'] != null
                      ? Map<String, dynamic>.from(log['user'] as Map)
                      : {};
                  final username = (userObj['username'] as String? ?? 'Staff')
                      .toLowerCase();
                  final status = (log['status'] as String? ?? '').toLowerCase();

                  if (_filterStatus != 'all' && status != _filterStatus) {
                    return false;
                  }
                  if (_searchQuery.isNotEmpty &&
                      !username.contains(_searchQuery)) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_turned_in_outlined,
                          size: 54,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No attendance records found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _searchQuery.isNotEmpty || _filterStatus != 'all'
                              ? 'Try clearing the search or filter'
                              : 'Staff clock-ins will appear here',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(attendanceHistoryProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final log = Map<String, dynamic>.from(
                        filtered[index] as Map,
                      );
                      final userObj = log['user'] != null
                          ? Map<String, dynamic>.from(log['user'] as Map)
                          : {};
                      final String username =
                          userObj['username'] as String? ?? 'Staff';
                      final String status =
                          (log['status'] as String? ?? 'present').toLowerCase();
                      final String? note = log['note'];
                      final String dateStr = log['date'] ?? '';
                      final DateTime dt = dateStr.isNotEmpty
                          ? _parseDateTime(dateStr)
                          : DateTime.now();

                      Color statusColor = const Color(0xFF10B981);
                      String statusLabel = 'PRESENT';
                      IconData statusIcon = Icons.check_circle_rounded;

                      if (status == 'absent') {
                        statusColor = const Color(0xFFEF4444);
                        statusLabel = 'ABSENT';
                        statusIcon = Icons.cancel_rounded;
                      } else if (status == 'off') {
                        statusColor = const Color(0xFFF59E0B);
                        statusLabel = 'OFF / LEAVE';
                        statusIcon = Icons.beach_access_rounded;
                      }

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: statusColor.withValues(
                                alpha: 0.12,
                              ),
                              child: Icon(
                                statusIcon,
                                color: statusColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          username,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Color(0xFF0F172A),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(
                                                alpha: 0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              statusLabel,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: statusColor,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                          if (isOwnerOrAdmin) ...[
                                            const SizedBox(width: 4),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 18,
                                                color: Color(0xFF64748B),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                              tooltip: 'Edit Attendance',
                                              onPressed: () =>
                                                  _openAddEditDialog(
                                                    context,
                                                    initialData: log,
                                                  ),
                                            ),
                                            const SizedBox(width: 6),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                size: 18,
                                                color: Color(0xFFEF4444),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                              tooltip: 'Delete Attendance',
                                              onPressed: () => _confirmDelete(
                                                context,
                                                ref,
                                                log,
                                                username,
                                                dateFormat.format(dt),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${dateFormat.format(dt)} • ${timeFormat.format(dt)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  if (note != null && note.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.notes_rounded,
                                            size: 14,
                                            color: Color(0xFF94A3B8),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              note,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('Failed to load attendance records: $err'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> log,
    String username,
    String formattedDate,
  ) {
    final rawId = log['id'] ?? log['ID'];
    final id = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;
    if (id <= 0) {
      showTopSnackBar(
        context,
        'Cannot delete: Invalid attendance record ID',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
            SizedBox(width: 8),
            Text('Delete Record'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete the attendance record for $username on $formattedDate?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await ref
                  .read(attendanceProvider.notifier)
                  .deleteAttendance(id);
              if (success && context.mounted) {
                ref.invalidate(attendanceHistoryProvider);
                ref.invalidate(attendanceProvider);
                showTopSnackBar(context, 'Attendance record deleted');
              } else if (context.mounted) {
                final err =
                    ref.read(attendanceProvider).error ??
                    'Failed to delete attendance';
                showTopSnackBar(context, err, backgroundColor: Colors.red[700]);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openAddEditDialog(
    BuildContext context, {
    Map<String, dynamic>? initialData,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AddEditAttendanceScreen(initialData: initialData),
      ),
    );
  }
}

class AddEditAttendanceScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialData;

  const AddEditAttendanceScreen({super.key, this.initialData});

  @override
  ConsumerState<AddEditAttendanceScreen> createState() =>
      _AddEditAttendanceScreenState();
}

class _AddEditAttendanceScreenState
    extends ConsumerState<AddEditAttendanceScreen> {
  int? _selectedUserId;
  DateTime _selectedDate = DateTime.now();
  String _selectedStatus = 'present';
  final TextEditingController _noteCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    if (data != null) {
      _selectedUserId = data['user_id'] is int
          ? data['user_id'] as int
          : int.tryParse(data['user_id']?.toString() ?? '');
      if (data['date'] != null) {
        final parsed = DateTime.tryParse(data['date'].toString());
        if (parsed != null) _selectedDate = parsed;
      }
      _selectedStatus = (data['status'] as String? ?? 'present').toLowerCase();
      _noteCtrl.text = data['note'] as String? ?? '';
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(usersProvider.notifier).fetchUsers();
      });
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _confirmDelete() async {
    final rawId = widget.initialData!['id'] ?? widget.initialData!['ID'];
    final attendanceId = rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '') ?? 0;
    if (attendanceId <= 0) {
      showTopSnackBar(
        context,
        'Cannot delete: Invalid attendance record ID',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Attendance'),
        content: const Text(
          'Are you sure you want to delete this attendance record?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => _isSaving = true);
      final success = await ref
          .read(attendanceProvider.notifier)
          .deleteAttendance(attendanceId);
      if (success && mounted) {
        ref.invalidate(attendanceHistoryProvider);
        ref.invalidate(attendanceProvider);
        showTopSnackBar(context, 'Attendance record deleted');
        Navigator.pop(context);
      } else if (mounted) {
        setState(() => _isSaving = false);
        final err =
            ref.read(attendanceProvider).error ?? 'Failed to delete attendance';
        showTopSnackBar(context, err, backgroundColor: Colors.red[700]);
      }
    }
  }

  Future<void> _save() async {
    final isEditing = widget.initialData != null;
    if (!isEditing && _selectedUserId == null) {
      showTopSnackBar(
        context,
        'Please select a staff member',
        backgroundColor: Colors.red[700],
      );
      return;
    }

    setState(() => _isSaving = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    bool success = false;
    if (isEditing) {
      final attendanceId = widget.initialData!['id'] is int
          ? widget.initialData!['id'] as int
          : int.tryParse(widget.initialData!['id']?.toString() ?? '') ?? 0;
      success = await ref
          .read(attendanceProvider.notifier)
          .updateAttendance(
            id: attendanceId,
            status: _selectedStatus,
            note: _noteCtrl.text.trim(),
            date: dateStr,
          );
    } else {
      success = await ref
          .read(attendanceProvider.notifier)
          .createManualAttendance(
            userId: _selectedUserId!,
            status: _selectedStatus,
            note: _noteCtrl.text.trim(),
            date: dateStr,
          );
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      ref.invalidate(attendanceHistoryProvider);
      ref.invalidate(attendanceProvider);
      showTopSnackBar(
        context,
        isEditing
            ? 'Attendance updated successfully'
            : 'Attendance record created',
      );
      Navigator.pop(context);
    } else if (mounted) {
      final err =
          ref.read(attendanceProvider).error ?? 'Failed to save attendance';
      showTopSnackBar(context, err, backgroundColor: Colors.red[700]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;
    final usersState = ref.watch(usersProvider);
    final dateFormat = DateFormat('yyyy-MM-dd (EEEE)');

    final userObj = widget.initialData?['user'] != null
        ? Map<String, dynamic>.from(widget.initialData!['user'] as Map)
        : null;
    final initialUsername = userObj?['username'] as String? ?? 'Staff';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Attendance' : 'Add Manual Attendance',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
              tooltip: 'Delete Record',
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Staff selector
                  const Text(
                    'Staff Member',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  if (isEditing)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        initialUsername,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    DropdownButtonFormField<int>(
                      initialValue: _selectedUserId,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'Select Staff...',
                      ),
                      items: usersState.users.map((u) {
                        return DropdownMenuItem<int>(
                          value: u.id,
                          child: Text(
                            '${u.username} (${u.role.toUpperCase()})',
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedUserId = val),
                    ),
                  const SizedBox(height: 16),

                  // Date picker
                  const Text(
                    'Date',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dateFormat.format(_selectedDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status chips
                  const Text(
                    'Attendance Status',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _StatusSelectChip(
                        label: 'Present',
                        color: const Color(0xFF10B981),
                        isSelected: _selectedStatus == 'present',
                        onTap: () =>
                            setState(() => _selectedStatus = 'present'),
                      ),
                      const SizedBox(width: 8),
                      _StatusSelectChip(
                        label: 'Absent',
                        color: const Color(0xFFEF4444),
                        isSelected: _selectedStatus == 'absent',
                        onTap: () => setState(() => _selectedStatus = 'absent'),
                      ),
                      const SizedBox(width: 8),
                      _StatusSelectChip(
                        label: 'Off/Leave',
                        color: const Color(0xFFF59E0B),
                        isSelected: _selectedStatus == 'off',
                        onTap: () => setState(() => _selectedStatus = 'off'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Note field
                  const Text(
                    'Notes (Optional)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText:
                          'e.g. Approved leave, sick with note, manual clock-in',
                      hintStyle: const TextStyle(fontSize: 12),
                      contentPadding: const EdgeInsets.all(10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00AA5B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditing ? 'Update Attendance' : 'Save Attendance',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSelectChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusSelectChip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.15)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : const Color(0xFF475569),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? const Color(0xFF0F172A);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? activeColor : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
