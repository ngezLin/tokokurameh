import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/users_provider.dart';
import '../../store/providers/store_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/notification_helper.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(usersProvider);
    final auth = ref.watch(authProvider);

    final visibleUsers = state.users.where((user) {
      if (auth.role == 'dev') return true;
      return auth.role == 'owner' &&
          auth.storeId != null &&
          user.storeId == auth.storeId &&
          user.role != 'dev';
    }).toList();

    final filteredUsers = visibleUsers.where((user) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          user.username.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (user.store?.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ??
              false);
      final matchesRole = _roleFilter == 'all' || user.role == _roleFilter;
      return matchesSearch && matchesRole;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/akun');
            }
          },
        ),
        title: const Text('Staff & User Management'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.read(usersProvider.notifier).fetchUsers(),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          // Search & Filter header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by username or store...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() => _searchQuery = val.trim());
                  },
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildRoleFilterChip('All', 'all'),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip('Cashier', 'cashier'),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip('Admin', 'admin'),
                      const SizedBox(width: 8),
                      _buildRoleFilterChip('Owner', 'owner'),
                      if (auth.role == 'dev') ...[
                        const SizedBox(width: 8),
                        _buildRoleFilterChip('Dev', 'dev'),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // User list
          Expanded(
            child: state.isLoading && state.users.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.error != null && state.users.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                ref.read(usersProvider.notifier).fetchUsers(),
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  )
                : filteredUsers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_off_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          visibleUsers.isEmpty
                              ? 'No staff accounts found.'
                              : 'No staff matching filter.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () =>
                        ref.read(usersProvider.notifier).fetchUsers(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        final isCurrentAccount =
                            auth.userId == user.id ||
                            auth.username == user.username;
                        final isDev = auth.role == 'dev';
                        final isSameStore =
                            auth.storeId != null &&
                            auth.storeId == user.storeId;
                        final canManage =
                            isDev ||
                            (auth.role == 'owner' &&
                                isSameStore &&
                                user.role != 'dev');

                        return UserCard(
                          user: user,
                          roleColor: _roleColor(user.role),
                          isCurrentAccount: isCurrentAccount,
                          canManage: canManage,
                          onEdit: () => _showUserForm(
                            context,
                            ref,
                            callerRole: auth.role ?? 'owner',
                            callerStoreId: auth.storeId,
                            user: user,
                          ),
                          onDelete: () => _confirmDelete(
                            context,
                            ref,
                            user.id,
                            user.username,
                            isCurrentAccount: isCurrentAccount,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton:
          auth.role == 'dev' || (auth.role == 'owner' && auth.storeId != null)
          ? FloatingActionButton.extended(
              onPressed: () => _showUserForm(
                context,
                ref,
                callerRole: auth.role ?? 'owner',
                callerStoreId: auth.storeId,
              ),
              backgroundColor: const Color(0xFF00AA5B),
              icon: const Icon(Icons.person_add_outlined, color: Colors.white),
              label: const Text(
                'Add Staff',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildRoleFilterChip(String label, String value) {
    final isSelected = _roleFilter == value;
    return FilterChip(
      label: Text(label),
      showCheckmark: false,
      selected: isSelected,
      selectedColor: const Color(0xFF00AA5B).withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? const Color(0xFF00AA5B) : Colors.grey[700],
      ),
      onSelected: (_) {
        setState(() => _roleFilter = value);
      },
    );
  }

  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'owner':
        return Colors.purple[700]!;
      case 'admin':
        return Colors.blue[700]!;
      case 'cashier':
        return const Color(0xFF00AA5B);
      case 'dev':
        return Colors.redAccent[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  void _showUserForm(
    BuildContext context,
    WidgetRef ref, {
    required String callerRole,
    int? callerStoreId,
    UserModel? user,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserFormPage(
          user: user,
          callerRole: callerRole,
          callerStoreId: callerStoreId,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    int id,
    String username, {
    required bool isCurrentAccount,
  }) async {
    if (isCurrentAccount) {
      showTopSnackBar(
        context,
        'Cannot delete your currently logged-in account',
        backgroundColor: Colors.orange[800],
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff Account?'),
        content: Text(
          'Are you sure you want to permanently delete "$username"? This staff member will no longer be able to log in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success = await ref.read(usersProvider.notifier).deleteUser(id);
      if (context.mounted) {
        if (success) {
          showTopSnackBar(
            context,
            'Staff account "$username" deleted successfully',
            backgroundColor: const Color(0xFF00AA5B),
          );
        } else {
          showTopSnackBar(
            context,
            'Failed to delete staff account',
            backgroundColor: Colors.red[700],
          );
        }
      }
    }
  }
}

class UserCard extends StatelessWidget {
  static Color getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'owner':
        return Colors.purple[700]!;
      case 'admin':
        return Colors.blue[700]!;
      case 'cashier':
        return const Color(0xFF00AA5B);
      case 'dev':
        return Colors.redAccent[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  final UserModel user;
  final Color roleColor;
  final bool isCurrentAccount;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const UserCard({
    super.key,
    required this.user,
    required this.roleColor,
    required this.isCurrentAccount,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final storeName =
        user.store?.name ??
        (user.storeId != null
            ? 'Store #${user.storeId}'
            : 'All Stores (Global)');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: roleColor.withValues(alpha: 0.12),
              child: Text(
                (user.username.isNotEmpty ? user.username[0] : 'U')
                    .toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: roleColor,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.username,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrentAccount) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'You',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Role Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: roleColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            color: roleColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // Store Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              user.storeId != null
                                  ? Icons.storefront_outlined
                                  : Icons.public_outlined,
                              size: 13,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              storeName,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (canManage)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                onSelected: (val) {
                  if (val == 'edit') onEdit();
                  if (val == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Edit Details'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    enabled: !isCurrentAccount,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: isCurrentAccount ? Colors.grey : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Delete Staff',
                          style: TextStyle(
                            color: isCurrentAccount ? Colors.grey : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class UserFormPage extends ConsumerStatefulWidget {
  final UserModel? user;
  final String callerRole;
  final int? callerStoreId;

  const UserFormPage({
    super.key,
    this.user,
    required this.callerRole,
    this.callerStoreId,
  });

  @override
  ConsumerState<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends ConsumerState<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameCtrl;
  late TextEditingController _passwordCtrl;
  String _selectedRole = 'cashier';
  int? _selectedStoreId;
  bool _isLoading = false;

  bool get _isStoreLocked => widget.callerStoreId != null;
  bool get _canManageDeveloperAccount =>
      widget.callerRole == 'dev' || widget.user?.role != 'dev';

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController(text: widget.user?.username ?? '');
    _passwordCtrl = TextEditingController();
    _selectedRole = widget.user?.role ?? 'cashier';
    _selectedStoreId = _isStoreLocked
        ? widget.callerStoreId
        : widget.user?.storeId;
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  List<String> get _allowedRoles {
    List<String> roles;
    if (widget.callerRole == 'dev') {
      roles = ['cashier', 'admin', 'owner', 'dev'];
    } else if (_isStoreLocked) {
      roles = ['cashier', 'admin', 'owner'];
    } else {
      roles = ['cashier', 'admin', 'owner'];
    }
    // Always include the existing user's role so the dropdown is never blank
    final existingRole = widget.user?.role;
    if (existingRole != null && !roles.contains(existingRole)) {
      roles = [existingRole, ...roles];
    }
    return roles;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final storeId = _isStoreLocked ? widget.callerStoreId : _selectedStoreId;

    // Enforce store selection for cashiers
    if (_selectedRole == 'cashier' && storeId == null) {
      showTopSnackBar(
        context,
        'Please assign a store for Cashier',
        backgroundColor: Colors.orange[800],
      );
      return;
    }

    setState(() => _isLoading = true);

    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final role = _selectedRole;

    bool success;
    if (widget.user != null) {
      success = await ref
          .read(usersProvider.notifier)
          .updateUser(
            id: widget.user!.id,
            username: username,
            password: password.isEmpty ? null : password,
            role: role,
            storeId: storeId ?? 0,
          );
    } else {
      success = await ref
          .read(usersProvider.notifier)
          .createUser(
            username: username,
            password: password,
            role: role,
            storeId: storeId,
          );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        showTopSnackBar(
          context,
          widget.user != null
              ? 'Staff account updated successfully!'
              : 'Staff account created successfully!',
          backgroundColor: const Color(0xFF00AA5B),
        );
        Navigator.pop(context);
      } else {
        showTopSnackBar(
          context,
          'Failed to save staff account. Username might already exist.',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_canManageDeveloperAccount) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Staff Member'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Only developer accounts can modify developer accounts.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final storesAsync = ref.watch(storesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(
          widget.user != null ? 'Edit Staff Member' : 'Add New Staff',
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assign staff credentials, role, and branch store access.',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),

              // Username
              TextFormField(
                controller: _usernameCtrl,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Username is required';
                  }
                  if (v.trim().length < 3) {
                    return 'Must be at least 3 characters';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                validator: (v) {
                  if (widget.user == null && (v == null || v.trim().isEmpty)) {
                    return 'Password is required';
                  }
                  if (v != null && v.isNotEmpty && v.length < 4) {
                    return 'Password must be at least 4 characters';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: widget.user != null
                      ? 'Password (leave blank to keep current)'
                      : 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Role Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                items: _allowedRoles
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(_formatRoleName(r)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _selectedRole = v;
                    });
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Staff Role',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Store Assignment (Locked card for branch owner, dropdown for dev/global)
              if (_isStoreLocked)
                storesAsync.when(
                  data: (stores) {
                    final store = stores.firstWhere(
                      (s) => s.id == widget.callerStoreId,
                      orElse: () => StoreModel(
                        id: widget.callerStoreId!,
                        name: 'Store #${widget.callerStoreId}',
                      ),
                    );
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 22,
                            color: Color(0xFF00AA5B),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Assigned Store Branch',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  store.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  size: 12,
                                  color: Colors.grey,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Locked',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  ),
                  error: (err, _) => Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Store #${widget.callerStoreId} (Locked)'),
                  ),
                )
              else
                storesAsync.when(
                  data: (stores) {
                    // If selected store ID isn't in list and is not null, fallback
                    final hasMatch = stores.any(
                      (s) => s.id == _selectedStoreId,
                    );
                    final effectiveStoreId = hasMatch ? _selectedStoreId : null;

                    final items = <DropdownMenuItem<int?>>[
                      if (_selectedRole == 'owner' || _selectedRole == 'dev')
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('ðŸŒ All Stores (Global Access)'),
                        ),
                      ...stores.map(
                        (s) => DropdownMenuItem<int?>(
                          value: s.id,
                          child: Text('ðŸª ${s.name}'),
                        ),
                      ),
                    ];

                    return DropdownButtonFormField<int?>(
                      initialValue: effectiveStoreId,
                      items: items,
                      onChanged: (v) {
                        setState(() => _selectedStoreId = v);
                      },
                      validator: (v) {
                        if (_selectedRole == 'cashier' && v == null) {
                          return 'Store assignment is required for Cashiers';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: 'Assigned Store Branch',
                        prefixIcon: const Icon(Icons.storefront_outlined),
                        helperText: _selectedRole == 'cashier'
                            ? 'Cashiers can only process sales at their assigned store.'
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  ),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Failed to load stores: $err',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00AA5B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          widget.user != null
                              ? 'Save Changes'
                              : 'Create Staff Account',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRoleName(String role) {
    switch (role.toLowerCase()) {
      case 'owner':
        return 'Owner (Full Access)';
      case 'admin':
        return 'Admin (Store Manager)';
      case 'cashier':
        return 'Cashier (Sales Operator)';
      case 'dev':
        return 'Developer (System Admin)';
      default:
        return role.toUpperCase();
    }
  }
}
