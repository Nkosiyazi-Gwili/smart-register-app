// screens/dashboard/tabs/leave_tab.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_register/models/leave.dart';
import 'package:smart_register/providers/leave_provider.dart';
import 'package:smart_register/utils/helpers.dart';
import 'package:smart_register/widgets/common/custom_card.dart';

class LeaveTab extends StatefulWidget {
  const LeaveTab({super.key});

  @override
  State<LeaveTab> createState() => _LeaveTabState();
}

class _LeaveTabState extends State<LeaveTab> {
  int _selectedIndex = 0; // 0: My Leaves, 1: Apply Leave

  @override
  void initState() {
    super.initState();
    _loadLeaves();
  }

  Future<void> _loadLeaves() async {
    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    await leaveProvider.loadLeaveApplications();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Selection
        _buildTabBar(),
        
        // Content based on selected tab
        Expanded(
          child: _selectedIndex == 0 
              ? const MyLeavesSection()
              : const ApplyLeaveSection(),
        ),
      ],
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
          _buildTabButton('My Leaves', 0),
          _buildTabButton('Apply Leave', 1),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, int index) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class MyLeavesSection extends StatefulWidget {
  const MyLeavesSection({super.key});

  @override
  State<MyLeavesSection> createState() => _MyLeavesSectionState();
}

class _MyLeavesSectionState extends State<MyLeavesSection> {
  String _filterStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final myLeaves = leaveProvider.leaveApplications;

    final filteredLeaves = _filterStatus == 'All' 
        ? myLeaves 
        : myLeaves.where((leave) => leave.status == _filterStatus).toList();

    return Column(
      children: [
        // Filter and Stats
        _buildFilterSection(myLeaves),
        
        // Leaves List
        Expanded(
          child: leaveProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildLeavesList(filteredLeaves),
        ),
      ],
    );
  }

  Widget _buildFilterSection(List<Leave> leaves) {
    final pendingCount = leaves.where((leave) => leave.status == 'pending').length;
    final approvedCount = leaves.where((leave) => leave.status == 'approved').length;
    final rejectedCount = leaves.where((leave) => leave.status == 'rejected').length;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Status Filter
          DropdownButtonFormField<String>(
            initialValue: _filterStatus,
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All Status')),
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'approved', child: Text('Approved')),
              DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
            ],
            onChanged: (value) => setState(() => _filterStatus = value!),
            decoration: const InputDecoration(
              labelText: 'Filter by Status',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          
          // Quick Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatChip('Pending', pendingCount, Colors.orange),
              _buildStatChip('Approved', approvedCount, Colors.green),
              _buildStatChip('Rejected', rejectedCount, Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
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
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildLeavesList(List<Leave> leaves) {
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
      onRefresh: () async {
        final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
        await leaveProvider.loadLeaveApplications();
      },
      child: ListView.builder(
        itemCount: leaves.length,
        itemBuilder: (context, index) {
          final leave = leaves[index];
          return _buildLeaveCard(leave);
        },
      ),
    );
  }

  // In the _buildLeaveCard method:
Widget _buildLeaveCard(Leave leave) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: CustomCard(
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
          '${leave.type} Leave', // Using the getter that converts leaveType to title case
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${DateFormat('MMM d').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
            Text('${leave.totalDays} day(s)'), // Using the getter
          ],
        ),
        trailing: Chip(
          label: Text(
            leave.status.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          backgroundColor: _getStatusColor(leave.status),
        ),
        onTap: () => _showLeaveDetails(leave),
      ),
    ),
  );
}

// In the _showLeaveDetails method:
  void _showLeaveDetails(Leave leave) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${leave.type} Leave Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLeaveDetailRow('Type', leave.type),
              _buildLeaveDetailRow('Period', '${DateFormat('MMM d, yyyy').format(leave.startDate)} - ${DateFormat('MMM d, yyyy').format(leave.endDate)}'),
              _buildLeaveDetailRow('Duration', '${leave.totalDays} day(s)'),
              _buildLeaveDetailRow('Status', leave.status),
              _buildLeaveDetailRow('Applied On', DateFormat('MMM d, yyyy').format(leave.appliedDate)), // Using getter
              if (leave.approvedBy != null)
                _buildLeaveDetailRow('Approved By', leave.approvedBy!),
              if (leave.approvedDate != null)
                _buildLeaveDetailRow('Approved On', DateFormat('MMM d, yyyy').format(leave.approvedDate!)),
              if (leave.rejectionReason != null)
                _buildLeaveDetailRow('Rejection Reason', leave.rejectionReason!),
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
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help;
    }
  } 

    Widget _buildLeaveDetailRow(String label, String value) {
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
  }

class ApplyLeaveSection extends StatefulWidget {
  const ApplyLeaveSection({super.key});

  @override
  State<ApplyLeaveSection> createState() => _ApplyLeaveSectionState();
}

// class ApplyLeaveSection extends StatefulWidget {
//   const ApplyLeaveSection({super.key});

//   @override
//   State<ApplyLeaveSection> createState() => _ApplyLeaveSectionState();
// }

class _ApplyLeaveSectionState extends State<ApplyLeaveSection> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _emergencyRelationshipController = TextEditingController();

  String _leaveType = 'sick'; // Note: lowercase to match your model
  DateTime? _startDate;
  DateTime? _endDate;
  int _totalDays = 0;

  final List<String> _leaveTypes = [
    'sick',
    'vacation', 
    'personal',
    'maternity',
    'paternity',
    'emergency'
  ];

  // Map for display names
  final Map<String, String> _leaveTypeDisplay = {
    'sick': 'Sick',
    'vacation': 'Vacation',
    'personal': 'Personal',
    'maternity': 'Maternity',
    'paternity': 'Paternity',
    'emergency': 'Emergency',
  };

  @override
  void dispose() {
    _reasonController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyRelationshipController.dispose();
    super.dispose();
  }

  Future<void> _submitLeave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      Helpers.showSnackBar(context, 'Please select start and end dates', isError: true);
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      Helpers.showSnackBar(context, 'End date cannot be before start date', isError: true);
      return;
    }

    // Create EmergencyContact object only if all fields are filled
    EmergencyContact? emergencyContact;
    final contactName = _emergencyContactController.text.trim();
    final contactPhone = _emergencyPhoneController.text.trim();
    final contactRelationship = _emergencyRelationshipController.text.trim();
    
    if (contactName.isNotEmpty && contactPhone.isNotEmpty && contactRelationship.isNotEmpty) {
      emergencyContact = EmergencyContact(
        name: contactName,
        phone: contactPhone,
        relationship: contactRelationship,
      );
    }

    final leave = Leave(
      id: '',
      user: 'current_user_id', // Will be replaced with actual user ID
      company: 'current_company_id', // Will be replaced with actual company ID
      leaveType: _leaveType, // Use leaveType instead of type
      startDate: _startDate!,
      endDate: _endDate!,
      reason: _reasonController.text.trim(),
      status: 'pending',
      approvedBy: null,
      approvedAt: null,
      rejectionReason: null,
      emergencyContact: emergencyContact,
      documents: [], // Empty documents array for new application
      appliedAt: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
    final success = await leaveProvider.applyForLeave(leave);

    if (success && mounted) {
      Helpers.showSnackBar(context, 'Leave application submitted successfully!');
      _resetForm();
    } else if (mounted) {
      Helpers.showSnackBar(
        context,
        leaveProvider.error ?? 'Failed to submit leave application',
        isError: true,
      );
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _reasonController.clear();
    _emergencyContactController.clear();
    _emergencyPhoneController.clear();
    _emergencyRelationshipController.clear();
    setState(() {
      _startDate = null;
      _endDate = null;
      _totalDays = 0;
      _leaveType = 'sick';
    });
  }

  Widget _buildEmergencyContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Emergency Contact Details (Optional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please fill all emergency contact fields if you want to provide this information',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _emergencyContactController,
          decoration: const InputDecoration(
            labelText: 'Contact Name',
            border: OutlineInputBorder(),
            hintText: 'Enter full name',
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _emergencyPhoneController,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(),
            hintText: 'Enter phone number',
          ),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _emergencyRelationshipController,
          decoration: const InputDecoration(
            labelText: 'Relationship',
            border: OutlineInputBorder(),
            hintText: 'e.g., Spouse, Parent, Sibling',
          ),
        ),
      ],
    );
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
          _totalDays = 0;
        } else {
          _totalDays = _calculateTotalDays();
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
        _totalDays = _calculateTotalDays();
      });
    }
  }

  int _calculateTotalDays() {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            // Header
            const Text(
              'Apply for Leave',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fill in the details below to submit your leave application',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Leave Type Dropdown
            DropdownButtonFormField<String>(
              initialValue: _leaveType,
              items: _leaveTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(_leaveTypeDisplay[type] ?? type),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _leaveType = newValue!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Leave Type',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Date Selection
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectStartDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _startDate != null
                                ? DateFormat('MMM d, yyyy').format(_startDate!)
                                : 'Select start date',
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: _selectEndDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _endDate != null
                                ? DateFormat('MMM d, yyyy').format(_endDate!)
                                : 'Select end date',
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Total Days Display
            if (_totalDays > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Total Days: $_totalDays',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Reason Field
            TextFormField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for Leave',
                border: OutlineInputBorder(),
                hintText: 'Please provide a detailed reason for your leave...',
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please provide a reason for leave';
                }
                if (value.trim().length < 10) {
                  return 'Please provide a more detailed reason (at least 10 characters)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Emergency Contact Section
            _buildEmergencyContactSection(),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _submitLeave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Submit Leave Application',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}