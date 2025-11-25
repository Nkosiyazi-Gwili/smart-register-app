import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_register/models/leave.dart';
import 'package:smart_register/models/attendance.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/leave_provider.dart';
import '../../../providers/department_provider.dart';
import '../../../providers/company_provider.dart';
import '../../../widgets/dashboard/stat_card.dart';
import '../../../widgets/common/custom_card.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    final departmentProvider = Provider.of<DepartmentProvider>(context, listen: false);
    final companyProvider = Provider.of<CompanyProvider>(context, listen: false);

    await Future.wait([
      userProvider.loadUsers(),
      attendanceProvider.loadAttendances(),
      leaveProvider.loadLeaveApplications(),
      departmentProvider.loadDepartments(),
      companyProvider.loadCompanies(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final departmentProvider = Provider.of<DepartmentProvider>(context);
    final companyProvider = Provider.of<CompanyProvider>(context);

    final activeUsers = userProvider.users.where((user) => user.status == 'active').toList();
    final todayAttendances = attendanceProvider.getTodayAttendances();
    final presentToday = todayAttendances.where((att) => att.isClockIn).length;
    final pendingLeaves = leaveProvider.leaveApplications.where((leave) => leave.status == 'pending').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showAdminNotifications(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshData(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(authProvider, context),
            
            const SizedBox(height: 24),
            
            // Admin Stats
            _buildAdminStats(
              totalEmployees: activeUsers.length,
              presentToday: presentToday,
              onLeave: pendingLeaves.length,
              totalDepartments: departmentProvider.departments.length,
            ),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions(context),
            
            const SizedBox(height: 24),
            
            // Pending Approvals
            _buildPendingApprovals(leaveProvider, context),
            
            const SizedBox(height: 24),
            
            // Recent Activity
            _buildRecentActivity(attendanceProvider, userProvider, context),
            
            const SizedBox(height: 24),
            
            // System Overview
            _buildSystemOverview(
              companyProvider: companyProvider,
              departmentProvider: departmentProvider,
              userProvider: userProvider,
              context: context,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(AuthProvider authProvider, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.purple, Colors.deepPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${authProvider.user?.firstName ?? 'Admin'}! 👋',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage your team and monitor system activities',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                _buildAdminBadge(authProvider.user?.role),
              ],
            ),
          ),
          const Icon(Icons.admin_panel_settings, size: 40, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildAdminBadge(String? role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role?.toUpperCase() ?? 'ADMIN',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAdminStats({
    required int totalEmployees,
    required int presentToday,
    required int onLeave,
    required int totalDepartments,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            StatCard(
              title: 'Total Employees',
              value: totalEmployees.toString(),
              unit: '',
              icon: Icons.people,
              color: Colors.blue,
            ),
            StatCard(
              title: 'Present Today',
              value: presentToday.toString(),
              unit: '',
              icon: Icons.check_circle,
              color: Colors.green,
            ),
            StatCard(
              title: 'On Leave',
              value: onLeave.toString(),
              unit: '',
              icon: Icons.beach_access,
              color: Colors.orange,
            ),
            StatCard(
              title: 'Departments',
              value: totalDepartments.toString(),
              unit: '',
              icon: Icons.business,
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildAdminAction(
              context,
              Icons.people,
              'User Management',
              Colors.blue,
              '/user-management',
            ),
            _buildAdminAction(
              context,
              Icons.business,
              'Departments',
              Colors.green,
              '/department-management',
            ),
            _buildAdminAction(
              context,
              Icons.beach_access,
              'Leave Management',
              Colors.orange,
              '/leave-management',
            ),
            _buildAdminAction(
              context,
              Icons.access_time,
              'Timesheets',
              Colors.purple,
              '/timesheets',
            ),
            _buildAdminAction(
              context,
              Icons.analytics,
              'Reports',
              Colors.red,
              '/reports',
            ),
            _buildAdminAction(
              context,
              Icons.settings,
              'Company Settings',
              Colors.grey,
              '/company-settings',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdminAction(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    String route,
  ) {
    return CustomCard(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPendingApprovals(LeaveProvider leaveProvider, BuildContext context) {
    final pendingLeaves = leaveProvider.leaveApplications
        .where((leave) => leave.status == 'pending')
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Pending Approvals',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            if (pendingLeaves.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  pendingLeaves.length.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (pendingLeaves.isEmpty)
          const CustomCard(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'No pending approvals',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          Column(
            children: pendingLeaves.map((leave) => _buildPendingLeaveItem(leave, context)).toList(),
          ),
        if (pendingLeaves.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pushNamed(context, '/leave-management'),
                child: const Text('View All Approvals'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPendingLeaveItem(Leave leave, BuildContext context) {
    return CustomCard(
      onTap: () => _showLeaveDetails(leave, context),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.beach_access, color: Colors.orange, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${leave.type} Leave',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${DateFormat('MMM d').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${leave.totalDays} day(s)',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(AttendanceProvider attendanceProvider, UserProvider userProvider, BuildContext context) {
    final recentAttendances = attendanceProvider.attendances.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (recentAttendances.isEmpty)
          const CustomCard(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'No recent activity',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
        else
          Column(
            children: recentAttendances.map((attendance) => _buildAttendanceItem(attendance, userProvider)).toList(),
          ),
      ],
    );
  }

  Widget _buildAttendanceItem(Attendance attendance, UserProvider userProvider) {
    final user = userProvider.getUserById(attendance.userId);
    final userName = user != null ? '${user.firstName} ${user.lastName}' : 'Unknown User';

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: attendance.isClockIn ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          attendance.isClockIn ? Icons.login : Icons.logout,
          color: attendance.isClockIn ? Colors.green : Colors.blue,
          size: 20,
        ),
      ),
      title: Text('$userName ${attendance.isClockIn ? 'Clocked In' : 'Clocked Out'}'),
      subtitle: Text(DateFormat('MMM d, yyyy HH:mm').format(attendance.timestamp)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getStatusColor(attendance.status).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          attendance.status.toUpperCase(),
          style: TextStyle(
            color: _getStatusColor(attendance.status),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSystemOverview({
    required CompanyProvider companyProvider,
    required DepartmentProvider departmentProvider,
    required UserProvider userProvider,
    required BuildContext context,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'System Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildSystemInfoCard(
              'Companies',
              companyProvider.companies.length.toString(),
              Icons.business,
              Colors.blue,
            ),
            _buildSystemInfoCard(
              'Departments',
              departmentProvider.departments.length.toString(),
              Icons.groups,
              Colors.green,
            ),
            _buildSystemInfoCard(
              'Active Users',
              userProvider.users.where((user) => user.status == 'active').length.toString(),
              Icons.person,
              Colors.orange,
            ),
            _buildSystemInfoCard(
              'System Status',
              'Online',
              Icons.cloud_done,
              Colors.green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSystemInfoCard(String title, String value, IconData icon, Color color) {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showAdminNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Notifications'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: const [
              ListTile(
                leading: Icon(Icons.warning, color: Colors.orange),
                title: Text('System Maintenance'),
                subtitle: Text('Scheduled for Saturday, 10:00 PM'),
              ),
              ListTile(
                leading: Icon(Icons.people, color: Colors.blue),
                title: Text('New Employee Onboarding'),
                subtitle: Text('3 new employees joining next week'),
              ),
              ListTile(
                leading: Icon(Icons.assessment, color: Colors.green),
                title: Text('Monthly Reports Ready'),
                subtitle: Text('November attendance reports are available'),
              ),
            ],
          ),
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

  Future<void> _refreshData(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    final departmentProvider = Provider.of<DepartmentProvider>(context, listen: false);
    final companyProvider = Provider.of<CompanyProvider>(context, listen: false);

    try {
      await Future.wait([
        userProvider.loadUsers(),
        attendanceProvider.loadAttendances(),
        leaveProvider.loadLeaveApplications(),
        departmentProvider.loadDepartments(),
        companyProvider.loadCompanies(),
      ]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data refreshed successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error refreshing data: $e')),
        );
      }
    }
  }

  void _showLeaveDetails(Leave leave, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${leave.type} Leave Request'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Employee', 'User ID: ${leave.userId}'),
              _buildDetailRow('Period', '${DateFormat('MMM d, yyyy').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
              _buildDetailRow('Duration', '${leave.totalDays} day(s)'),
              _buildDetailRow('Status', leave.status),
              _buildDetailRow('Applied On', DateFormat('MMM d, yyyy').format(leave.appliedDate)),
              const SizedBox(height: 8),
              const Text('Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(leave.reason),
              if (leave.emergencyContact != null && !leave.emergencyContact!.isEmpty) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Emergency Contact', leave.emergencyContactString),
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
              Navigator.pushNamed(context, '/leave-management');
            },
            child: const Text('Manage'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
}