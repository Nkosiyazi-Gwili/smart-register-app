// screens/dashboard/tabs/departments_tab.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/department.dart';
import '../../../../widgets/common/search_field.dart';

class DepartmentsTab extends StatefulWidget {
  const DepartmentsTab({super.key});

  @override
  State<DepartmentsTab> createState() => _DepartmentsTabState();
}

class _DepartmentsTabState extends State<DepartmentsTab> {
  final TextEditingController _searchController = TextEditingController();
  final List<Department> _departments = [
    Department(
      id: '1',
      name: 'Development',
      description: 'Software development team',
      managerId: '1',
      companyId: 'company1',
      employeeCount: 45,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now()
    ),
    Department(
      id: '2',
      name: 'Design',
      description: 'UI/UX design team',
      managerId: '2',
      companyId: 'company1',
      employeeCount: 12,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    Department(
      id: '3',
      name: 'Human Resources',
      description: 'HR and recruitment',
      managerId: '3',
      companyId: 'company1',
      employeeCount: 8,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now()
    ),
    Department(
      id: '4',
      name: 'Finance',
      description: 'Finance and accounting',
      managerId: '4',
      companyId: 'company1',
      employeeCount: 6,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now()
    ),
    Department(
      id: '5',
      name: 'Marketing',
      description: 'Marketing and sales',
      managerId: '5',
      companyId: 'company1',
      employeeCount: 15,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  List<Department> _filteredDepartments = [];

  @override
  void initState() {
    super.initState();
    _filteredDepartments = _departments;
    _searchController.addListener(_filterDepartments);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterDepartments() {
    final searchTerm = _searchController.text.toLowerCase();
    setState(() {
      _filteredDepartments = _departments.where((dept) {
        return dept.name.toLowerCase().contains(searchTerm) ||
              (dept.description?.toLowerCase().contains(searchTerm) ?? false);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and Stats
        _buildHeaderSection(),
        
        // Departments List
        Expanded(
          child: _filteredDepartments.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.business_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No departments found'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredDepartments.length,
                  itemBuilder: (context, index) {
                    final department = _filteredDepartments[index];
                    return _buildDepartmentCard(department, context);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    final totalEmployees = _departments.fold(0, (sum, dept) => sum + dept.employeeCount);
    
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchField(
              controller: _searchController,
              hintText: 'Search departments...',
              onChanged: (_) => _filterDepartments(),
              onClear: _filterDepartments,
            ),
          ),

          // Statistics
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[100]!),
            ),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Departments', _departments.length.toString(), Icons.business),
                _buildStatItem('Total Employees', totalEmployees.toString(), Icons.people),
                _buildStatItem('Active', _departments.length.toString(), Icons.check_circle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: Colors.blue),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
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

  Widget _buildDepartmentCard(Department department, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getDepartmentColor(department.name).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getDepartmentIcon(department.name),
            color: _getDepartmentColor(department.name),
          ),
        ),
        title: Text(
          department.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (department.description != null)
              Text(department.description!),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.people, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${department.employeeCount} employees'),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                department.isActive ? 'Active' : 'Inactive',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: department.isActive ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) => _handleDepartmentAction(value, department, context),
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit Department')),
                const PopupMenuItem(value: 'manage', child: Text('Manage Team')),
                const PopupMenuItem(value: 'stats', child: Text('View Statistics')),
                const PopupMenuItem(value: 'archive', child: Text('Archive Department')),
              ],
            ),
          ],
        ),
        onTap: () => _showDepartmentDetails(department, context),
      ),
    );
  }

  Color _getDepartmentColor(String departmentName) {
    switch (departmentName.toLowerCase()) {
      case 'development':
        return Colors.blue;
      case 'design':
        return Colors.purple;
      case 'human resources':
        return Colors.green;
      case 'finance':
        return Colors.orange;
      case 'marketing':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getDepartmentIcon(String departmentName) {
    switch (departmentName.toLowerCase()) {
      case 'development':
        return Icons.code;
      case 'design':
        return Icons.design_services;
      case 'human resources':
        return Icons.people;
      case 'finance':
        return Icons.attach_money;
      case 'marketing':
        return Icons.campaign;
      default:
        return Icons.business;
    }
  }

  void _showDepartmentDetails(Department department, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Department Details - ${department.name}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDepartmentDetailRow('Name', department.name),
              if (department.description != null)
                _buildDepartmentDetailRow('Description', department.description!),
              _buildDepartmentDetailRow('Manager ID', department.managerId ?? 'Not assigned'),
              _buildDepartmentDetailRow('Employee Count', department.employeeCount.toString()),
              _buildDepartmentDetailRow('Created', DateFormat('MMM d, yyyy').format(department.createdAt)),
              _buildDepartmentDetailRow('Status', department.isActive ? 'Active' : 'Inactive'),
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
              _showEditDepartmentDialog(department, context);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentDetailRow(String label, String value) {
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

  void _handleDepartmentAction(String action, Department department, BuildContext context) {
    switch (action) {
      case 'edit':
        _showEditDepartmentDialog(department, context);
        break;
      case 'manage':
        _manageDepartmentTeam(department, context);
        break;
      case 'stats':
        _viewDepartmentStats(department, context);
        break;
      case 'archive':
        _archiveDepartment(department, context);
        break;
    }
  }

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

  void _showEditDepartmentDialog(Department department, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Department'),
        content: const Text('Department editing feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Department editing feature coming soon!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _manageDepartmentTeam(Department department, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage ${department.name} Team'),
        content: const Text('Team management feature will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _viewDepartmentStats(Department department, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${department.name} Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatDetailItem('Total Employees', department.employeeCount.toString(), Icons.people),
            _buildStatDetailItem('Present Today', '${(department.employeeCount * 0.85).round()}', Icons.check_circle),
            _buildStatDetailItem('On Leave', '${(department.employeeCount * 0.05).round()}', Icons.beach_access),
            _buildStatDetailItem('Avg. Attendance', '96%', Icons.trending_up),
            _buildStatDetailItem('Productivity', '89%', Icons.work),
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

  Widget _buildStatDetailItem(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  void _archiveDepartment(Department department, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Department'),
        content: Text('Are you sure you want to archive ${department.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${department.name} archived')),
              );
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}