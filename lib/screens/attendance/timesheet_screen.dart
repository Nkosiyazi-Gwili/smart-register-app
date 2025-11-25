import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_register/models/attendance.dart';

import '../../providers/attendance_provider.dart';
import '../../widgets/common/loading_indicator.dart';

class TimesheetScreen extends StatefulWidget {
  const TimesheetScreen({super.key});

  @override
  State<TimesheetScreen> createState() => _TimesheetScreenState();
}

class _TimesheetScreenState extends State<TimesheetScreen> {
  DateTime _selectedMonth = DateTime.now();
  int _totalEntries = 0;
  int _presentDays = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAttendanceData();
    });
  }

  Future<void> _loadAttendanceData() async {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    await provider.loadUserAttendances('current_user_id'); // Replace with actual user ID
  }

  void _calculateStats(List<Attendance> records) {
    final filteredRecords = records.where((record) =>
        record.timestamp.month == _selectedMonth.month &&
        record.timestamp.year == _selectedMonth.year).toList();
    
    _totalEntries = filteredRecords.length;
    
    // Count unique days with clock-ins
    final uniqueDays = filteredRecords
        .where((record) => record.isClockIn)
        .map((record) => DateFormat('yyyy-MM-dd').format(record.timestamp))
        .toSet()
        .length;
    
    _presentDays = uniqueDays;
  }

  double _calculateTotalHours(List<Attendance> records) {
    final monthlyRecords = records.where((record) =>
        record.timestamp.month == _selectedMonth.month &&
        record.timestamp.year == _selectedMonth.year).toList();

    double totalHours = 0.0;

    // Group records by date
    final recordsByDate = <String, List<Attendance>>{};
    for (final record in monthlyRecords) {
      final dateKey = DateFormat('yyyy-MM-dd').format(record.timestamp);
      if (!recordsByDate.containsKey(dateKey)) {
        recordsByDate[dateKey] = [];
      }
      recordsByDate[dateKey]!.add(record);
    }

    // Calculate hours for each day
    for (final dateRecords in recordsByDate.values) {
      // Sort records by timestamp
      dateRecords.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      
      Attendance? clockInRecord;
      
      for (final record in dateRecords) {
        if (record.isClockIn) {
          clockInRecord = record;
        } else if (record.isClockOut && clockInRecord != null) {
          final duration = record.timestamp.difference(clockInRecord.timestamp);
          totalHours += duration.inMinutes / 60.0; // Convert minutes to hours
          clockInRecord = null;
        }
      }
    }

    return totalHours;
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != _selectedMonth) {
      setState(() {
        _selectedMonth = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final records = attendanceProvider.attendances;
    
    _calculateStats(records);
    final totalHours = _calculateTotalHours(records);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timesheet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectMonth(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAttendanceData,
          ),
        ],
      ),
      body: attendanceProvider.isLoading
          ? const LoadingIndicator(message: 'Loading timesheet...')
          : Column(
              children: [
                // Month Selector and Stats
                _buildMonthSelector(context),
                _buildStatsOverview(totalHours),
                
                // Timesheet List
                Expanded(
                  child: _buildTimesheetList(attendanceProvider),
                ),
              ],
            ),
    );
  }

  Widget _buildMonthSelector(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_selectedMonth),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectMonth(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsOverview(double totalHours) {
    final avgDailyHours = _presentDays > 0 ? totalHours / _presentDays : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem('Total Hours', totalHours.toStringAsFixed(1), Icons.access_time, Colors.blue),
          ),
          Expanded(
            child: _buildStatItem('Present Days', _presentDays.toString(), Icons.calendar_today, Colors.green),
          ),
          Expanded(
            child: _buildStatItem('Avg Daily', avgDailyHours.toStringAsFixed(1), Icons.timeline, Colors.orange),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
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
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimesheetList(AttendanceProvider provider) {
    final monthlyRecords = provider.attendances.where((record) =>
        record.timestamp.month == _selectedMonth.month &&
        record.timestamp.year == _selectedMonth.year).toList();

    if (monthlyRecords.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No records for selected month'),
          ],
        ),
      );
    }

    // Group records by date
    final recordsByDate = <String, List<Attendance>>{};
    for (final record in monthlyRecords) {
      final dateKey = DateFormat('yyyy-MM-dd').format(record.timestamp);
      if (!recordsByDate.containsKey(dateKey)) {
        recordsByDate[dateKey] = [];
      }
      recordsByDate[dateKey]!.add(record);
    }

    // Convert to list and sort by date (newest first)
    final sortedDates = recordsByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final dateKey = sortedDates[index];
        final dateRecords = recordsByDate[dateKey]!;
        final date = DateTime.parse(dateKey);
        
        // Sort records by timestamp for this date
        dateRecords.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        
        // Calculate hours worked for this day
        final dayHours = _calculateDayHours(dateRecords);
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date header
                Text(
                  DateFormat('EEEE, MMMM d').format(date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Attendance records for this day
                ...dateRecords.map((record) => _buildAttendanceRecord(record)),
                
                // Daily summary
                if (dayHours > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Daily Total:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          '${dayHours.toStringAsFixed(2)} hours',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceRecord(Attendance record) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getStatusColor(record.status).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(record.type),
              color: _getStatusColor(record.status),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.typeDisplay,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  record.timeDisplay,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                if (record.location?.address != null)
                  Text(
                    record.location!.address!,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Chip(
            label: Text(
              record.status.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
            backgroundColor: _getStatusColor(record.status),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  double _calculateDayHours(List<Attendance> dayRecords) {
    double dayHours = 0.0;
    Attendance? clockInRecord;
    
    for (final record in dayRecords) {
      if (record.isClockIn) {
        clockInRecord = record;
      } else if (record.isClockOut && clockInRecord != null) {
        final duration = record.timestamp.difference(clockInRecord.timestamp);
        dayHours += duration.inMinutes / 60.0;
        clockInRecord = null;
      }
    }
    
    return dayHours;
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

  IconData _getStatusIcon(String type) {
    switch (type.toLowerCase()) {
      case 'in':
        return Icons.login;
      case 'out':
        return Icons.logout;
      default:
        return Icons.help;
    }
  }
}