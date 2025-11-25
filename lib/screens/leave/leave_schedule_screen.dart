import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LeaveScheduleScreen extends StatefulWidget {
  const LeaveScheduleScreen({super.key});

  @override
  State<LeaveScheduleScreen> createState() => _LeaveScheduleScreenState();
}

class _LeaveScheduleScreenState extends State<LeaveScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  final List<Map<String, dynamic>> _scheduledLeaves = [
    {
      'id': '1',
      'type': 'Vacation',
      'startDate': DateTime(2024, 12, 20),
      'endDate': DateTime(2024, 12, 31),
      'status': 'Approved',
      'employee': 'John Doe',
      'department': 'Development',
    },
    {
      'id': '2',
      'type': 'Sick',
      'startDate': DateTime(2024, 12, 15),
      'endDate': DateTime(2024, 12, 16),
      'status': 'Approved',
      'employee': 'Sarah Smith',
      'department': 'Design',
    },
    {
      'id': '3',
      'type': 'Personal',
      'startDate': DateTime(2024, 12, 10),
      'endDate': DateTime(2024, 12, 10),
      'status': 'Approved',
      'employee': 'Mike Johnson',
      'department': 'Marketing',
    },
    {
      'id': '4',
      'type': 'Vacation',
      'startDate': DateTime(2024, 12, 25),
      'endDate': DateTime(2024, 12, 27),
      'status': 'Pending',
      'employee': 'Emily Brown',
      'department': 'HR',
    },
  ];

  List<Map<String, dynamic>> get _leavesForSelectedMonth {
    return _scheduledLeaves.where((leave) {
      return leave['startDate'].month == _selectedDate.month &&
             leave['startDate'].year == _selectedDate.year;
    }).toList();
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectMonth(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Month Selector
          _buildMonthSelector(),
          
          // Statistics
          _buildStatistics(),
          
          // Leaves List
          Expanded(
            child: _buildLeavesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_selectedDate),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    final approved = _leavesForSelectedMonth.where((l) => l['status'] == 'Approved').length;
    final pending = _leavesForSelectedMonth.where((l) => l['status'] == 'Pending').length;
    final total = _leavesForSelectedMonth.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard('Total', total.toString(), Icons.list, Colors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard('Approved', approved.toString(), Icons.check_circle, Colors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard('Pending', pending.toString(), Icons.pending, Colors.orange),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeavesList() {
    if (_leavesForSelectedMonth.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.beach_access, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No scheduled leaves for this month'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _leavesForSelectedMonth.length,
      itemBuilder: (context, index) {
        final leave = _leavesForSelectedMonth[index];
        return _buildLeaveScheduleItem(leave, context);
      },
    );
  }

  Widget _buildLeaveScheduleItem(Map<String, dynamic> leave, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  leave['employee'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    leave['status'],
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: _getStatusColor(leave['status']),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${leave['department']} • ${leave['type']} Leave',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${DateFormat('MMM d').format(leave['startDate'])} - ${DateFormat('MMM d, yyyy').format(leave['endDate'])}',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${_calculateDuration(leave['startDate'], leave['endDate'])} day(s)',
                ),
              ],
            ),
            if (leave['status'] == 'Pending')
              const SizedBox(height: 8),
            if (leave['status'] == 'Pending')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _approveLeave(leave, context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                      ),
                      child: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _rejectLeave(leave, context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  int _calculateDuration(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + delta);
    });
  }

  void _approveLeave(Map<String, dynamic> leave, BuildContext context) {
    setState(() {
      leave['status'] = 'Approved';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${leave['employee']}\'s leave approved')),
    );
  }

  void _rejectLeave(Map<String, dynamic> leave, BuildContext context) {
    setState(() {
      leave['status'] = 'Rejected';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${leave['employee']}\'s leave rejected')),
    );
  }
}