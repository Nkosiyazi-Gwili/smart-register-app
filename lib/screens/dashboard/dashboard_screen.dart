// screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_register/providers/auth_provider.dart';
import 'package:smart_register/providers/attendance_provider.dart';
import 'package:smart_register/providers/leave_provider.dart';

// Import tab screens
import 'tabs/overview_tab.dart';
import 'tabs/attendance_tab.dart';
import 'tabs/leave_tab.dart';
import 'tabs/leave_management_tab.dart';
import 'tabs/reports_tab.dart';
import 'tabs/users_tab.dart';
import 'tabs/departments_tab.dart';
import 'tabs/company_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // Define tabs based on user roles
  final Map<String, List<Map<String, dynamic>>> _roleTabs = {
    'employee': [
      {'id': 'overview', 'name': 'Overview', 'icon': Icons.dashboard},
      {'id': 'attendance', 'name': 'Attendance', 'icon': Icons.access_time},
      {'id': 'leave', 'name': 'My Leave', 'icon': Icons.beach_access},
    ],
    'manager': [
      {'id': 'overview', 'name': 'Overview', 'icon': Icons.dashboard},
      {'id': 'attendance', 'name': 'Attendance', 'icon': Icons.access_time},
      {'id': 'leave', 'name': 'My Leave', 'icon': Icons.beach_access},
      {'id': 'leave-management', 'name': 'Team Leaves', 'icon': Icons.list_alt},
      {'id': 'reports', 'name': 'Reports', 'icon': Icons.analytics},
    ],
    'admin': [
      {'id': 'overview', 'name': 'Overview', 'icon': Icons.dashboard},
      {'id': 'attendance', 'name': 'Attendance', 'icon': Icons.access_time},
      {'id': 'leave', 'name': 'My Leave', 'icon': Icons.beach_access},
      {'id': 'leave-management', 'name': 'All Leaves', 'icon': Icons.list_alt},
      {'id': 'users', 'name': 'Users', 'icon': Icons.people},
      {'id': 'departments', 'name': 'Departments', 'icon': Icons.business},
      {'id': 'reports', 'name': 'Reports', 'icon': Icons.analytics},
      {'id': 'company', 'name': 'Company', 'icon': Icons.settings},
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    
    await attendanceProvider.loadUserAttendances('current_user_id');
    await leaveProvider.loadLeaveApplications();
  }

  List<Map<String, dynamic>> get _currentUserTabs {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role.toLowerCase() ?? 'employee';
    
    return _roleTabs[userRole] ?? _roleTabs['employee']!;
  }

  Widget _buildCurrentTab() {
    final currentTab = _currentUserTabs[_currentIndex];
    final tabId = currentTab['id'] as String;

    switch (tabId) {
      case 'overview':
        return const OverviewTab();
      case 'attendance':
        return const AttendanceTab();
      case 'leave':
        return const LeaveTab();
      case 'leave-management':
        return const LeaveManagementTab();
      case 'users':
        return const UsersTab();
      case 'departments':
        return const DepartmentsTab();
      case 'reports':
        return const ReportsTab();
      case 'company':
        return const CompanyTab();
      default:
        return const OverviewTab();
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final tabs = _currentUserTabs;

    return Scaffold(
      appBar: AppBar(
      title: Text(tabs[_currentIndex]['name'] as String),
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        // Show add user button only on Users tab
        if (_currentUserTabs[_currentIndex]['id'] == 'users')
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showAddUserDialog(context),
          ),
          // Show add department button only on Departments tab
        if (_currentUserTabs[_currentIndex]['id'] == 'departments')
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDepartmentDialog(context),
          ),
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () => _showNotifications(context),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadData,
        ),
        PopupMenuButton<String>(
          onSelected: (value) => _handleMenuSelection(value, context),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(value: 'profile', child: Text('Profile')),
            const PopupMenuItem(value: 'settings', child: Text('Settings')),
            const PopupMenuItem(value: 'logout', child: Text('Logout')),
          ],
        ),
      ],
    ),
      body: _buildCurrentTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: tabs.map((tab) {
          return BottomNavigationBarItem(
            icon: Icon(tab['icon'] as IconData),
            label: tab['name'] as String,
          );
        }).toList(),
      ),
    );
  }

  // Add this method to handle add department
  void _showAddDepartmentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Department'),
        content: const Text('Department creation feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Department creation feature coming soon!')),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  // Add this method to handle add user
  void _showAddUserDialog(BuildContext context) {
    // You can either show the dialog directly or navigate to a separate screen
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

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.info, color: Colors.blue),
              title: Text('System Update'),
              subtitle: Text('New features available'),
            ),
            ListTile(
              leading: Icon(Icons.event, color: Colors.green),
              title: Text('Holiday Notice'),
              subtitle: Text('Office closed on Dec 25'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleMenuSelection(String value, BuildContext context) {
    switch (value) {
      case 'profile':
        Navigator.pushNamed(context, '/profile');
        break;
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
      case 'logout':
        _showLogoutDialog(context);
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}