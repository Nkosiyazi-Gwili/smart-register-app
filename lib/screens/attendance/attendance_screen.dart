import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_register/providers/attendance_provider.dart';
import 'package:smart_register/models/attendance.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final Map<String, List<Attendance>> _groupedRecords = {};

  @override
  void initState() {
    super.initState();
    _loadAttendanceData();
  }

  Future<void> _loadAttendanceData() async {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    await provider.loadUserAttendances('current_user_id'); // Replace with actual user ID
    _updateGroupedRecords(provider.attendances);
  }

  void _updateGroupedRecords(List<Attendance> records) {
    _groupedRecords.clear();
    for (final record in records) {
      final monthYear = DateFormat('MMMM yyyy').format(record.timestamp);
      if (!_groupedRecords.containsKey(monthYear)) {
        _groupedRecords[monthYear] = [];
      }
      _groupedRecords[monthYear]!.add(record);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final todayAttendances = attendanceProvider.getTodayAttendances();

    // Update grouped records when provider data changes
    if (_groupedRecords.isEmpty && attendanceProvider.attendances.isNotEmpty) {
      _updateGroupedRecords(attendanceProvider.attendances);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAttendanceData,
          ),
        ],
      ),
      body: _buildAttendanceContent(attendanceProvider, todayAttendances),
      floatingActionButton: _buildFloatingActionButton(attendanceProvider, todayAttendances),
    );
  }

  Widget _buildAttendanceContent(AttendanceProvider provider, List<Attendance> todayAttendances) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${provider.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAttendanceData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.attendances.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.access_time, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No attendance records found'),
          ],
        ),
      );
    }

    return ListView(
      children: [
        // Today's attendance summary
        _buildTodaySummary(todayAttendances),
        
        // Attendance history
        ..._buildAttendanceHistory(),
      ],
    );
  }

  Widget _buildTodaySummary(List<Attendance> todayAttendances) {
    final lastAttendance = todayAttendances.isNotEmpty ? todayAttendances.first : null;
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Attendance",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (lastAttendance != null) ...[
              _buildAttendanceStatus(lastAttendance),
              const SizedBox(height: 8),
              Text(
                'Last action: ${DateFormat('HH:mm').format(lastAttendance.timestamp)}',
                style: const TextStyle(color: Colors.grey),
              ),
            ] else ...[
              const Text(
                'No attendance recorded today',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceStatus(Attendance attendance) {
    final status = attendance.isClockIn ? 'Clocked In' : 'Clocked Out';
    final color = attendance.isClockIn ? Colors.green : Colors.blue;
    
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          status,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildAttendanceHistory() {
    final months = _groupedRecords.keys.toList()..sort((a, b) => b.compareTo(a));
    
    return months.map((month) {
      // Sort records within each month by timestamp (newest first)
      final monthRecords = _groupedRecords[month]!..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              month,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          ...monthRecords.map((record) => _buildAttendanceRecord(record)),
        ],
      );
    }).toList();
  }

  Widget _buildAttendanceRecord(Attendance record) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: record.isClockIn ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            record.isClockIn ? Icons.login : Icons.logout,
            color: record.isClockIn ? Colors.green : Colors.blue,
            size: 20,
          ),
        ),
        title: Text(DateFormat('EEEE, MMMM d').format(record.timestamp)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${record.typeDisplay} at ${DateFormat('HH:mm').format(record.timestamp)}'),
            if (record.hasLocation && record.location!.address != null)
              Text(
                record.location!.address!,
                style: const TextStyle(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Chip(
          label: Text(
            record.status.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          backgroundColor: _getStatusColor(record.status),
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton(AttendanceProvider provider, List<Attendance> todayAttendances) {
    final canClockIn = _canClockIn(todayAttendances);
    final canClockOut = _canClockOut(todayAttendances);

    if (!canClockIn && !canClockOut) return null;

    return FloatingActionButton(
      onPressed: () {
        if (canClockIn) {
          _showClockInDialog(provider);
        } else if (canClockOut) {
          _showClockOutDialog(provider);
        }
      },
      backgroundColor: canClockIn ? Colors.green : Colors.blue,
      child: Icon(
        canClockIn ? Icons.login : Icons.logout,
        color: Colors.white,
      ),
    );
  }

  bool _canClockIn(List<Attendance> todayAttendances) {
    if (todayAttendances.isEmpty) return true;
    final lastAttendance = todayAttendances.first;
    return lastAttendance.isClockOut;
  }

  bool _canClockOut(List<Attendance> todayAttendances) {
    if (todayAttendances.isEmpty) return false;
    final lastAttendance = todayAttendances.first;
    return lastAttendance.isClockIn;
  }

  Future<void> _showClockInDialog(AttendanceProvider provider) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clock In'),
        content: const Text('Are you sure you want to clock in?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clock In'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        // For web demo, use mock location
        final success = await provider.clockIn(
          userId: 'current_user_id',
          selfieBase64: 'mock_selfie_data', // Placeholder for web
          latitude: 1.3521, // Mock coordinates
          longitude: 103.8198, // Mock coordinates
          address: 'Office Location',
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Clocked in successfully!')),
          );
          // Refresh the data after clocking in
          _loadAttendanceData();
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(provider.error ?? 'Failed to clock in')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _showClockOutDialog(AttendanceProvider provider) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clock Out'),
        content: const Text('Are you sure you want to clock out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clock Out'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        // For web demo, use mock location
        final success = await provider.clockOut(
          userId: 'current_user_id',
          latitude: 1.3521, // Mock coordinates
          longitude: 103.8198, // Mock coordinates
          address: 'Office Location',
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Clocked out successfully!')),
          );
          // Refresh the data after clocking out
          _loadAttendanceData();
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(provider.error ?? 'Failed to clock out')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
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
}