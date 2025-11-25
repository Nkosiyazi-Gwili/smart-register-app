// screens/dashboard/tabs/overview_tab.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_register/providers/attendance_provider.dart';
import 'package:smart_register/providers/auth_provider.dart';
import 'package:smart_register/providers/leave_provider.dart';
import 'package:smart_register/widgets/dashboard/quick_action.dart';
import 'package:smart_register/widgets/common/custom_card.dart';
import 'package:smart_register/models/leave.dart';
import 'package:intl/intl.dart';
import '../stats_overview.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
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

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final leaveProvider = Provider.of<LeaveProvider>(context);

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(),
            
            const SizedBox(height: 24),
            
            // Stats Overview
            const StatsOverview(),
            
            const SizedBox(height: 24),
            
            // Today's Attendance Status
            _buildAttendanceStatus(attendanceProvider),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions(context),
            
            const SizedBox(height: 24),
            
            // Pending Leaves
            if (leaveProvider.pendingLeaves.isNotEmpty)
              _buildPendingLeaves(leaveProvider, context),
            
            const SizedBox(height: 24),
            
            // Recent Activity
            _buildRecentActivity(attendanceProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.blue, Colors.lightBlue],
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
                  'Good ${_getGreeting()}, ${authProvider.user?.firstName ?? 'User'}! 👋',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Welcome back to Smart Register',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.waving_hand, size: 40, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatus(AttendanceProvider provider) {
    final todayAttendances = provider.getTodayAttendances();
    String status = 'Not Clocked In';
    Color color = Colors.grey;
    IconData icon = Icons.access_time;
    String timeInfo = '';

    if (todayAttendances.isNotEmpty) {
      final lastAttendance = todayAttendances.first;
      if (lastAttendance.isClockIn) {
        status = 'Clocked In';
        color = Colors.green;
        icon = Icons.check_circle;
        timeInfo = 'Clocked in at: ${lastAttendance.timeDisplay}';
      } else if (lastAttendance.isClockOut) {
        status = 'Clocked Out';
        color = Colors.blue;
        icon = Icons.done_all;
        timeInfo = 'Clocked out at: ${lastAttendance.timeDisplay}';
      }
    }

    return CustomCard(
      onTap: () => Navigator.pushNamed(context, '/attendance'),
      child: Row(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Attendance",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (timeInfo.isNotEmpty)
                  Text(
                    timeInfo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
          children: const [
            QuickAction(
              icon: Icons.access_time,
              title: 'Clock In/Out',
              route: '/attendance',
              color: Colors.blue,
            ),
            QuickAction(
              icon: Icons.beach_access,
              title: 'Apply Leave',
              route: '/apply-leave',
              color: Colors.green,
            ),
            QuickAction(
              icon: Icons.bar_chart,
              title: 'Timesheet',
              route: '/timesheet',
              color: Colors.orange,
            ),
            QuickAction(
              icon: Icons.support,
              title: 'Report Issue',
              route: '/report-issue',
              color: Colors.red,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPendingLeaves(LeaveProvider provider, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pending Leave Requests',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...provider.pendingLeaves.take(3).map((leave) => ListTile(
          leading: const Icon(Icons.beach_access, color: Colors.orange),
          title: Text('${leave.type} Leave'),
          subtitle: Text('${DateFormat('MMM d').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
          trailing: const Chip(
            label: Text('Pending', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.orange,
          ),
          onTap: () => _viewLeaveDetails(leave, context),
        )),
        if (provider.pendingLeaves.length > 3)
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/leave'),
            child: const Text('View All'),
          ),
      ],
    );
  }

  Widget _buildRecentActivity(AttendanceProvider attendanceProvider) {
    final recentAttendances = attendanceProvider.attendances.take(2).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (recentAttendances.isNotEmpty)
          ...recentAttendances.map((attendance) => ListTile(
            leading: Icon(
              attendance.isClockIn ? Icons.login : Icons.logout,
              color: attendance.isClockIn ? Colors.green : Colors.blue,
            ),
            title: Text(attendance.isClockIn ? 'Clock In' : 'Clock Out'),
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
          ))
        else
          const ListTile(
            leading: Icon(Icons.info, color: Colors.grey),
            title: Text('No recent activity'),
            subtitle: Text('Your attendance records will appear here'),
          ),
      ],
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

  void _viewLeaveDetails(Leave leave, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${leave.type} Leave Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLeaveDetailRow('From', DateFormat('MMM d, yyyy').format(leave.startDate)),
              _buildLeaveDetailRow('To', DateFormat('MMM d, yyyy').format(leave.endDate)),
              _buildLeaveDetailRow('Duration', '${leave.totalDays} days'),
              _buildLeaveDetailRow('Status', leave.status),
              const SizedBox(height: 8),
              const Text('Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(leave.reason),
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

  Widget _buildLeaveDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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