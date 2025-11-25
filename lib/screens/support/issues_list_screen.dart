import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class IssuesListScreen extends StatefulWidget {
  const IssuesListScreen({super.key});

  @override
  State<IssuesListScreen> createState() => _IssuesListScreenState();
}

class _IssuesListScreenState extends State<IssuesListScreen> {
  final List<Map<String, dynamic>> _issues = [
    {
      'id': '1',
      'title': 'Login Issue',
      'category': 'Technical',
      'priority': 'High',
      'status': 'Open',
      'description': 'Unable to login to the system with correct credentials.',
      'reportedDate': DateTime.now().subtract(const Duration(hours: 2)),
      'assignedTo': 'Tech Support',
    },
    {
      'id': '2',
      'title': 'System Slow',
      'category': 'Technical',
      'priority': 'Medium',
      'status': 'In Progress',
      'description': 'System is running very slow during peak hours.',
      'reportedDate': DateTime.now().subtract(const Duration(days: 1)),
      'assignedTo': 'IT Department',
    },
    {
      'id': '3',
      'title': 'Printer Not Working',
      'category': 'Facilities',
      'priority': 'Medium',
      'status': 'Resolved',
      'description': 'Office printer in room 203 is not printing.',
      'reportedDate': DateTime.now().subtract(const Duration(days: 3)),
      'resolvedDate': DateTime.now().subtract(const Duration(days: 1)),
      'assignedTo': 'Facilities Team',
    },
    {
      'id': '4',
      'title': 'Leave Balance Incorrect',
      'category': 'HR',
      'priority': 'High',
      'status': 'Open',
      'description': 'My leave balance is showing incorrect numbers.',
      'reportedDate': DateTime.now().subtract(const Duration(days: 2)),
      'assignedTo': 'HR Department',
    },
    {
      'id': '5',
      'title': 'Mobile App Crash',
      'category': 'Technical',
      'priority': 'Critical',
      'status': 'In Progress',
      'description': 'App crashes when trying to view attendance history.',
      'reportedDate': DateTime.now().subtract(const Duration(hours: 6)),
      'assignedTo': 'Development Team',
    },
  ];

  String _filterStatus = 'All';
  String _filterCategory = 'All';

  List<Map<String, dynamic>> get _filteredIssues {
    return _issues.where((issue) {
      final matchesStatus = _filterStatus == 'All' || issue['status'] == _filterStatus;
      final matchesCategory = _filterCategory == 'All' || issue['category'] == _filterCategory;
      return matchesStatus && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reported Issues'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/report-issue'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          _buildFiltersSection(),
          
          // Issues List
          Expanded(
            child: _filteredIssues.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.support_agent, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No issues found'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredIssues.length,
                    itemBuilder: (context, index) {
                      final issue = _filteredIssues[index];
                      return _buildIssueCard(issue, context);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _filterStatus,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Status')),
                DropdownMenuItem(value: 'Open', child: Text('Open')),
                DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                DropdownMenuItem(value: 'Resolved', child: Text('Resolved')),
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
              initialValue: _filterCategory,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Categories')),
                DropdownMenuItem(value: 'Technical', child: Text('Technical')),
                DropdownMenuItem(value: 'HR', child: Text('HR')),
                DropdownMenuItem(value: 'Facilities', child: Text('Facilities')),
                DropdownMenuItem(value: 'Administrative', child: Text('Administrative')),
              ],
              onChanged: (value) {
                setState(() {
                  _filterCategory = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssueCard(Map<String, dynamic> issue, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getStatusColor(issue['status']).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getStatusIcon(issue['status']),
            color: _getStatusColor(issue['status']),
            size: 20,
          ),
        ),
        title: Text(
          issue['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${issue['category']}'),
            Text('Priority: ${issue['priority']}'),
            Text('Assigned to: ${issue['assignedTo']}'),
            Text(
              'Reported: ${DateFormat('MMM d, yyyy').format(issue['reportedDate'])}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Chip(
              label: Text(
                issue['status'],
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              backgroundColor: _getStatusColor(issue['status']),
            ),
            const SizedBox(height: 4),
            Chip(
              label: Text(
                issue['priority'],
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              backgroundColor: _getPriorityColor(issue['priority']),
            ),
          ],
        ),
        onTap: () => _showIssueDetails(issue, context),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Open':
        return Colors.orange;
      case 'In Progress':
        return Colors.blue;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Open':
        return Icons.error_outline;
      case 'In Progress':
        return Icons.build;
      case 'Resolved':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Low':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'High':
        return Colors.red;
      case 'Critical':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showIssueDetails(Map<String, dynamic> issue, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(issue['title']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIssueDetailRow('Category', issue['category']),
              _buildIssueDetailRow('Priority', issue['priority']),
              _buildIssueDetailRow('Status', issue['status']),
              _buildIssueDetailRow('Assigned To', issue['assignedTo']),
              _buildIssueDetailRow(
                'Reported Date', 
                DateFormat('MMMM d, yyyy - HH:mm').format(issue['reportedDate'])
              ),
              if (issue['resolvedDate'] != null)
                _buildIssueDetailRow(
                  'Resolved Date', 
                  DateFormat('MMMM d, yyyy - HH:mm').format(issue['resolvedDate'])
                ),
              const SizedBox(height: 8),
              const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(issue['description']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (issue['status'] != 'Resolved')
            TextButton(
              onPressed: () => _followUpIssue(issue, context),
              child: const Text('Follow Up'),
            ),
        ],
      ),
    );
  }

  Widget _buildIssueDetailRow(String label, String value) {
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

  void _followUpIssue(Map<String, dynamic> issue, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Follow Up Issue'),
        content: const Text('Your follow-up message has been sent to the support team.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}