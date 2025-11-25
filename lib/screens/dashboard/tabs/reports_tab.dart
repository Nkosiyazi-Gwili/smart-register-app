// screens/dashboard/tabs/reports_tab.dart
import 'package:flutter/material.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  String _selectedPeriod = 'week';
  
  final List<ReportData> _reportData = [
    ReportData(
      id: '1',
      date: DateTime(2024, 1, 1),
      present: 45,
      absent: 3,
      late: 2,
      attendanceRate: 94,
    ),
    ReportData(
      id: '2',
      date: DateTime(2024, 1, 2),
      present: 44,
      absent: 4,
      late: 2,
      attendanceRate: 92,
    ),
    ReportData(
      id: '3',
      date: DateTime(2024, 1, 3),
      present: 46,
      absent: 2,
      late: 1,
      attendanceRate: 96,
    ),
    ReportData(
      id: '4',
      date: DateTime(2024, 1, 4),
      present: 43,
      absent: 5,
      late: 3,
      attendanceRate: 89,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Main Card Container
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Title and Period Selector
                  _buildHeader(),
                  
                  const SizedBox(height: 24),
                  
                  // Summary Cards
                  _buildSummaryCards(),
                  
                  const SizedBox(height: 24),
                  
                  // Daily Reports List
                  _buildReportsList(),
                  
                  const SizedBox(height: 16),
                  
                  // Export Button
                  _buildExportButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Attendance Reports',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPeriod,
              onChanged: (String? newValue) {
                setState(() {
                  _selectedPeriod = newValue!;
                });
              },
              items: const [
                DropdownMenuItem(
                  value: 'week',
                  child: Text('This Week'),
                ),
                DropdownMenuItem(
                  value: 'month',
                  child: Text('This Month'),
                ),
                DropdownMenuItem(
                  value: 'quarter',
                  child: Text('This Quarter'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            value: '24',
            label: 'Employees Today',
            color: Colors.blue,
            backgroundColor: Colors.blue[50]!,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            value: '92%',
            label: 'Attendance Rate',
            color: Colors.green,
            backgroundColor: Colors.green[50]!,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String value,
    required String label,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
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
      ),
    );
  }

  Widget _buildReportsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Reports',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ..._reportData.map((report) => _buildReportItem(report)),
      ],
    );
  }

  Widget _buildReportItem(ReportData report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Date and Attendance Rate
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(report.date),
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getRateColor(report.attendanceRate).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${report.attendanceRate}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getRateColor(report.attendanceRate),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  count: report.present,
                  label: 'Present',
                  color: Colors.green,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  count: report.absent,
                  label: 'Absent',
                  color: Colors.red,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  count: report.late,
                  label: 'Late',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required int count,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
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

  Widget _buildExportButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _exportReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Export Report',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${_getWeekday(date.weekday)}, ${_getMonth(date.month)} ${date.day}, ${date.year}';
  }

  String _getWeekday(int weekday) {
    switch (weekday) {
      case 1: return 'Monday';
      case 2: return 'Tuesday';
      case 3: return 'Wednesday';
      case 4: return 'Thursday';
      case 5: return 'Friday';
      case 6: return 'Saturday';
      case 7: return 'Sunday';
      default: return '';
    }
  }

  String _getMonth(int month) {
    switch (month) {
      case 1: return 'January';
      case 2: return 'February';
      case 3: return 'March';
      case 4: return 'April';
      case 5: return 'May';
      case 6: return 'June';
      case 7: return 'July';
      case 8: return 'August';
      case 9: return 'September';
      case 10: return 'October';
      case 11: return 'November';
      case 12: return 'December';
      default: return '';
    }
  }

  Color _getRateColor(int rate) {
    if (rate >= 90) return Colors.green;
    if (rate >= 80) return Colors.orange;
    return Colors.red;
  }

  void _exportReport() {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting report...'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class ReportData {
  final String id;
  final DateTime date;
  final int present;
  final int absent;
  final int late;
  final int attendanceRate;

  ReportData({
    required this.id,
    required this.date,
    required this.present,
    required this.absent,
    required this.late,
    required this.attendanceRate,
  });
}