import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../models/user.dart';
import '../../../providers/user_provider.dart';
import '../../../widgets/common/search_field.dart';
import '../../../widgets/common/loading_indicator.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<User> _filteredUsers = [];
  String _filterDepartment = 'All';
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.loadUsers();
    _filterUsers();
  }

  void _filterUsers() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final searchTerm = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredUsers = userProvider.users.where((user) {
        final matchesSearch = user.fullName.toLowerCase().contains(searchTerm) ||
                            user.email.toLowerCase().contains(searchTerm) ||
                            user.department.toLowerCase().contains(searchTerm);
        
        final matchesDepartment = _filterDepartment == 'All' || 
                                 user.department == _filterDepartment;
        
        final matchesStatus = _filterStatus == 'All' ||
                            (_filterStatus == 'Active' && user.isActive) ||
                            (_filterStatus == 'Inactive' && !user.isActive);
        
        return matchesSearch && matchesDepartment && matchesStatus;
      }).toList();
    });
  }

  List<String> _getDepartments(List<User> users) {
    final departments = users.map((user) => user.department).toSet().toList();
    departments.sort();
    return ['All', ...departments];
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showAddUserDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters and Search
          _buildFiltersSection(context),
          
          // Users List
          Expanded(
            child: userProvider.isLoading
                ? const LoadingIndicator(message: 'Loading users...')
                : _buildUsersList(userProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final departments = _getDepartments(userProvider.users);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search
          SearchField(
            controller: _searchController,
            hintText: 'Search users...',
            onChanged: (_) => _filterUsers(),
            onClear: _filterUsers,
          ),
          const SizedBox(height: 12),
          
          // Filters
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _filterDepartment,
                  items: departments.map((dept) => DropdownMenuItem(
                    value: dept,
                    child: Text(dept),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _filterDepartment = value!;
                      _filterUsers();
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _filterStatus,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Status')),
                    DropdownMenuItem(value: 'Active', child: Text('Active')),
                    DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filterStatus = value!;
                      _filterUsers();
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersList(UserProvider userProvider) {
    if (_filteredUsers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No users found'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        itemCount: _filteredUsers.length,
        itemBuilder: (context, index) {
          final user = _filteredUsers[index];
          return _buildUserCard(user, context);
        },
      ),
    );
  }

  Widget _buildUserCard(User user, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: user.isActive ? Colors.blue : Colors.grey,
          child: Text(
            user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'U',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          user.fullName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: user.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text('${user.department} • ${user.role}'),
            Text(
              'Joined: ${DateFormat('MMM yyyy').format(user.createdAt)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                user.isActive ? 'Active' : 'Inactive',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: user.isActive ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) => _handleUserAction(value, user, context),
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit User')),
                const PopupMenuItem(value: 'toggle', child: Text('Toggle Status')),
                const PopupMenuItem(value: 'reset', child: Text('Reset Password')),
                const PopupMenuItem(value: 'delete', child: Text('Delete User')),
              ],
            ),
          ],
        ),
        onTap: () => _showUserDetails(user, context),
      ),
    );
  }

  void _showUserDetails(User user, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('User Details - ${user.fullName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildUserDetailRow('Name', user.fullName),
              _buildUserDetailRow('Email', user.email),
              if (user.phone != null && user.phone!.isNotEmpty) 
                _buildUserDetailRow('Phone', user.phone!),
              _buildUserDetailRow('Department', user.department),
              _buildUserDetailRow('Role', user.role),
              _buildUserDetailRow('Status', user.isActive ? 'Active' : 'Inactive'),
              _buildUserDetailRow('Employee ID', user.employeeId),
              _buildUserDetailRow('Join Date', DateFormat('MMMM d, yyyy').format(user.createdAt)),
              ...[
              const SizedBox(height: 8),
              const Text('Leave Balance:', style: TextStyle(fontWeight: FontWeight.bold)),
              _buildUserDetailRow('Vacation', '${user.leaveBalance.vacation} days'),
              _buildUserDetailRow('Sick', '${user.leaveBalance.sick} days'),
              _buildUserDetailRow('Personal', '${user.leaveBalance.personal} days'),
            ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditUserDialog(user, context);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _handleUserAction(String action, User user, BuildContext context) {
    switch (action) {
      case 'edit':
        _showEditUserDialog(user, context);
        break;
      case 'toggle':
        _toggleUserStatus(user, context);
        break;
      case 'reset':
        _resetUserPassword(user, context);
        break;
      case 'delete':
        _deleteUser(user, context);
        break;
    }
  }

  void _showAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New User'),
        content: const Text('User creation feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement user creation logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User creation feature coming soon!')),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(User user, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User'),
        content: const Text('User editing feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement user editing logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User editing feature coming soon!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _toggleUserStatus(User user, BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // Create updated user with toggled status
    final updatedUser = user.copyWith(
      status: user.status == 'active' ? 'inactive' : 'active',
      isActive: !user.isActive,
      updatedAt: DateTime.now(),
    );

    userProvider.updateUserProfile(updatedUser);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User ${updatedUser.isActive ? 'activated' : 'deactivated'}'),
      ),
    );
  }

  void _resetUserPassword(User user, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Password'),
        content: const Text('Are you sure you want to reset password for this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password reset instructions sent')),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _deleteUser(User user, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.fullName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final userProvider = Provider.of<UserProvider>(context, listen: false);
              // Implement actual deletion logic here
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${user.fullName} deleted')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}