// screens/dashboard/tabs/leave_management_tab.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../models/leave.dart';
import '../../../../providers/leave_provider.dart';
import '../../../../widgets/common/search_field.dart';
import '../../../../widgets/common/loading_indicator.dart';

class LeaveManagementTab extends StatefulWidget {
  const LeaveManagementTab({super.key});

  @override
  State<LeaveManagementTab> createState() => _LeaveManagementTabState();
}

class _LeaveManagementTabState extends State<LeaveManagementTab> {
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'Pending';
  String _filterType = 'All';

  @override
  void initState() {
    super.initState();
    _loadLeaves();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLeaves() async {
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    await leaveProvider.loadLeaveApplications();
  }

  List<Leave> _getFilteredLeaves(List<Leave> leaves) {
    return leaves.where((leave) {
      final matchesStatus = _filterStatus == 'All' || leave.status == _filterStatus;
      final matchesType = _filterType == 'All' || leave.type == _filterType;
      final matchesSearch = _searchController.text.isEmpty ||
          leave.reason.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          leave.type.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          leave.userId.toLowerCase().contains(_searchController.text.toLowerCase());
      
      return matchesStatus && matchesType && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final filteredLeaves = _getFilteredLeaves(leaveProvider.leaveApplications);

    return Column(
      children: [
        // Filters
        _buildFiltersSection(),
        
        // Stats Summary
        _buildStatsSummary(leaveProvider.leaveApplications),
        
        // Leaves List
        Expanded(
          child: leaveProvider.isLoading
              ? const LoadingIndicator(message: 'Loading leave applications...')
              : _buildLeavesList(filteredLeaves, context),
        ),
      ],
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search
          SearchField(
            controller: _searchController,
            hintText: 'Search leave applications...',
            onChanged: (_) => setState(() {}),
            onClear: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          
          // Status and Type Filters
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _filterStatus,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Status')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Approved', child: Text('Approved')),
                    DropdownMenuItem(value: 'Rejected', child: Text('Rejected')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filterStatus = value!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _filterType,
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Types')),
                    DropdownMenuItem(value: 'Vacation', child: Text('Vacation')),
                    DropdownMenuItem(value: 'Sick', child: Text('Sick')),
                    DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                    DropdownMenuItem(value: 'Emergency', child: Text('Emergency')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filterType = value!;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Type',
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

  Widget _buildStatsSummary(List<Leave> leaves) {
    final pendingCount = leaves.where((leave) => leave.status == 'Pending').length;
    final approvedCount = leaves.where((leave) => leave.status == 'Approved').length;
    final rejectedCount = leaves.where((leave) => leave.status == 'Rejected').length;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Pending', pendingCount, Colors.orange),
          _buildStatItem('Approved', approvedCount, Colors.green),
          _buildStatItem('Rejected', rejectedCount, Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildLeavesList(List<Leave> leaves, BuildContext context) {
    if (leaves.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.beach_access, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No leave applications found'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLeaves,
      child: ListView.builder(
        itemCount: leaves.length,
        itemBuilder: (context, index) {
          final leave = leaves[index];
          return _buildLeaveCard(leave, context);
        },
      ),
    );
  }

  Widget _buildLeaveCard(Leave leave, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getStatusColor(leave.status).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getStatusIcon(leave.status),
            color: _getStatusColor(leave.status),
            size: 20,
          ),
        ),
        title: Text(
          '${leave.type} Leave',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Employee: ${leave.userId}'),
            Text('${DateFormat('MMM d').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
            Text('${leave.totalDays} day(s)'),
            if (leave.approvedBy != null)
              Text('Approved by: ${leave.approvedBy}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Chip(
              label: Text(
                leave.status,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              backgroundColor: _getStatusColor(leave.status),
            ),
            if (leave.status == 'Pending')
              const SizedBox(height: 4),
            if (leave.status == 'Pending')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check, size: 18, color: Colors.green),
                    onPressed: () => _approveLeave(leave, context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: Colors.red),
                    onPressed: () => _rejectLeave(leave, context),
                  ),
                ],
              ),
          ],
        ),
        onTap: () => _showLeaveDetails(leave, context),
      ),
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

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle;
      case 'Rejected':
        return Icons.cancel;
      case 'Pending':
        return Icons.pending;
      default:
        return Icons.help;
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
              _buildLeaveDetailRow('Employee ID', leave.userId),
              _buildLeaveDetailRow('Type', leave.type),
              _buildLeaveDetailRow('Period', '${DateFormat('MMM d, yyyy').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
              _buildLeaveDetailRow('Duration', '${leave.totalDays} day(s)'),
              _buildLeaveDetailRow('Status', leave.status),
              _buildLeaveDetailRow('Applied On', DateFormat('MMM d, yyyy').format(leave.appliedDate)),
              if (leave.approvedBy != null)
                _buildLeaveDetailRow('Approved By', leave.approvedBy!),
              if (leave.approvedDate != null)
                _buildLeaveDetailRow('Approved On', DateFormat('MMM d, yyyy').format(leave.approvedDate!)),
              if (leave.comments != null)
                _buildLeaveDetailRow('Comments', leave.comments!),
               if (leave.emergencyContact != null && !leave.emergencyContact!.isEmpty)
                 _buildLeaveDetailRow('Emergency Contact', leave.emergencyContactString),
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
          if (leave.status == 'Pending') ...[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _approveLeave(leave, context);
              },
              child: const Text('Approve'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _rejectLeave(leave, context);
              },
              child: const Text('Reject'),
            ),
          ],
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

  void _approveLeave(Leave leave, BuildContext context) {
    _showCommentDialog(leave, 'Approve', context);
  }

  void _rejectLeave(Leave leave, BuildContext context) {
    _showCommentDialog(leave, 'Reject', context);
  }

  void _showCommentDialog(Leave leave, String action, BuildContext context) {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action Leave Application'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to $action this leave application?'),
            const SizedBox(height: 16),
            TextField(
              controller: commentController,
              decoration: const InputDecoration(
                labelText: 'Comments (Optional)',
                border: OutlineInputBorder(),
                hintText: 'Add any comments for the employee...',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _processLeaveAction(leave, action, commentController.text, context);
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  Future<void> _processLeaveAction(Leave leave, String action, String comments, BuildContext context) async {
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    final status = action == 'Approve' ? 'Approved' : 'Rejected';
    
    try {
      await leaveProvider.updateLeaveStatus(leave.id, status, comments);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Leave application ${action.toLowerCase()}d')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to $action leave application: $e')),
        );
      }
    }
  }
}