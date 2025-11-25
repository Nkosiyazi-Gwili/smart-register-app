import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_register/models/leave.dart';

import '../../../providers/leave_provider.dart';
import '../../../widgets/common/custom_card.dart';
import '../../../widgets/common/app_button.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLeaves();
    });
  }

  Future<void> _loadLeaves() async {
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    await leaveProvider.loadLeaveApplications();
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/apply-leave'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLeaves,
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab Bar
          _buildTabBar(),
          
          // Tab Content
          Expanded(
            child: _selectedTab == 0
                ? _buildMyLeaves(leaveProvider)
                : _buildLeaveBalance(leaveProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton('My Leaves', 0),
          ),
          Expanded(
            child: _buildTabButton('Leave Balance', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, int tabIndex) {
    final isSelected = _selectedTab == tabIndex;
    return Material(
      color: isSelected ? Colors.blue : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => setState(() => _selectedTab = tabIndex),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMyLeaves(LeaveProvider leaveProvider) {
    if (leaveProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final leaves = leaveProvider.leaveApplications;

    if (leaves.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.beach_access, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No leave applications found'),
            SizedBox(height: 8),
            Text(
              'Apply for your first leave using the + button',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLeaves,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: leaves.length,
        itemBuilder: (context, index) {
          final leave = leaves[index];
          return _buildLeaveItem(leave, context);
        },
      ),
    );
  }

  Widget _buildLeaveItem(Leave leave, BuildContext context) {
    return CustomCard(
      onTap: () => _showLeaveDetails(leave, context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                leave.type,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Chip(
                label: Text(
                  leave.status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: _getStatusColor(leave.status),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${DateFormat('MMM d, yyyy').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text('${leave.totalDays} day(s)'),
          const SizedBox(height: 8),
          Text(
            leave.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Applied: ${DateFormat('MMM d, yyyy').format(leave.appliedDate)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (leave.status == 'Pending')
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () => _editLeave(leave, context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                      onPressed: () => _cancelLeave(leave, context),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveBalance(LeaveProvider leaveProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Leave Balance Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildBalanceCard('Vacation', 18, 5, Colors.green),
                _buildBalanceCard('Sick', 12, 2, Colors.orange),
                _buildBalanceCard('Personal', 6, 1, Colors.blue),
                _buildBalanceCard('Emergency', 5, 0, Colors.red),
              ],
            ),
            const SizedBox(height: 24),
            
            // Leave Statistics
            _buildLeaveStatistics(leaveProvider),
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(String type, int total, int used, Color color) {
    final remaining = total - used;
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              type,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$remaining',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              'days remaining',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$used/$total used',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveStatistics(LeaveProvider leaveProvider) {
    final leaves = leaveProvider.leaveApplications;
    final approved = leaves.where((l) => l.status == 'Approved').length;
    final pending = leaves.where((l) => l.status == 'Pending').length;
    final rejected = leaves.where((l) => l.status == 'Rejected').length;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leave Statistics',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatRow('Total Applications', leaves.length.toString(), Icons.list),
            _buildStatRow('Approved', approved.toString(), Icons.check_circle, color: Colors.green),
            _buildStatRow('Pending', pending.toString(), Icons.pending, color: Colors.orange),
            _buildStatRow('Rejected', rejected.toString(), Icons.cancel, color: Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, {Color color = Colors.blue}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          onPressed: () => Navigator.pushNamed(context, '/apply-leave'),
          text: 'Apply for Leave',
        ),
        const SizedBox(height: 12),
        AppButton(
          onPressed: () => Navigator.pushNamed(context, '/leave-schedule'),
          text: 'View Leave Schedule',
          variant: ButtonVariant.outlined,
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showLeaveDetails(Leave leave, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${leave.type} Leave Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Type', leave.type),
              _buildDetailRow('Period', '${DateFormat('MMM d, yyyy').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
              _buildDetailRow('Duration', '${leave.totalDays} day(s)'),
              _buildDetailRow('Status', leave.status),
              _buildDetailRow('Applied On', DateFormat('MMM d, yyyy').format(leave.appliedDate)),
              if (leave.approvedBy != null && leave.approvedBy!.isNotEmpty)
                _buildDetailRow('Approved By', leave.approvedBy!),
              if (leave.approvedDate != null)
                _buildDetailRow('Approved On', DateFormat('MMM d, yyyy').format(leave.approvedDate!)),
              if (leave.comments != null && leave.comments!.isNotEmpty)
                _buildDetailRow('Comments', leave.comments!),
              if (leave.emergencyContact != null && !leave.emergencyContact!.isEmpty)
                _buildDetailRow('Emergency Contact', leave.emergencyContactString),
              const SizedBox(height: 8),
              const Text('Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(leave.reason),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (leave.status == 'Pending')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _editLeave(leave, context);
              },
              child: const Text('Edit'),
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

  void _editLeave(Leave leave, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Leave'),
        content: const Text('Leave editing feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement leave editing logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Leave editing feature coming soon!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelLeave(Leave leave, BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Leave'),
        content: const Text('Are you sure you want to cancel this leave application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
        await leaveProvider.cancelLeaveApplication(leave.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Leave application cancelled')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to cancel leave: $e')),
        );
      }
    }
  }
}