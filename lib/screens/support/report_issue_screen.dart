import 'package:flutter/material.dart';

import '../../../core/utils/helpers.dart';
import '../../../widgets/common/app_button.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _stepsController = TextEditingController();

  String _category = 'Technical';
  String _priority = 'Medium';
  final List<String> _attachments = [];

  final List<String> _categories = [
    'Technical',
    'HR',
    'Facilities',
    'Administrative',
    'Other'
  ];

  final List<String> _priorities = [
    'Low',
    'Medium',
    'High',
    'Critical'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _submitIssue() {
    if (!_formKey.currentState!.validate()) return;

    // Simulate issue submission
    final issueData = {
      'title': _titleController.text.trim(),
      'category': _category,
      'priority': _priority,
      'description': _descriptionController.text.trim(),
      'steps': _stepsController.text.trim(),
      'attachments': _attachments,
      'timestamp': DateTime.now(),
    };

    // Here you would typically send the data to your backend
    print('Issue submitted: $issueData');

    Helpers.showSnackBar(context, 'Issue reported successfully! Our team will review it soon.');
    
    // Clear form
    _titleController.clear();
    _descriptionController.clear();
    _stepsController.clear();
    setState(() {
      _category = 'Technical';
      _priority = 'Medium';
      _attachments.clear();
    });
  }

  void _addAttachment() {
    // Simulate adding attachment
    setState(() {
      _attachments.add('attachment_${_attachments.length + 1}.jpg');
    });
    
    Helpers.showSnackBar(context, 'Attachment added (simulated)');
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/issues-list'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Category
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: _categories.map((category) => DropdownMenuItem(
                  value: category,
                  child: Text(category),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _category = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Priority
              DropdownButtonFormField<String>(
                initialValue: _priority,
                items: _priorities.map((priority) => DropdownMenuItem(
                  value: priority,
                  child: Row(
                    children: [
                      _getPriorityIcon(priority),
                      const SizedBox(width: 8),
                      Text(priority),
                    ],
                  ),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _priority = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Issue Title',
                  border: OutlineInputBorder(),
                  hintText: 'Brief description of the issue',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter issue title';
                  }
                  if (value.length < 5) {
                    return 'Title must be at least 5 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Detailed Description',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                  hintText: 'Describe the issue in detail...',
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please describe the issue';
                  }
                  if (value.length < 20) {
                    return 'Please provide a detailed description (min 20 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Steps to Reproduce
              TextFormField(
                controller: _stepsController,
                decoration: const InputDecoration(
                  labelText: 'Steps to Reproduce (Optional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                  hintText: 'Step-by-step instructions to reproduce the issue...',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Attachments
              _buildAttachmentsSection(),
              const SizedBox(height: 24),

              // Submit Button
              AppButton(
                onPressed: _submitIssue,
                text: 'Submit Issue Report',
                width: double.infinity,
              ),
              const SizedBox(height: 16),

              // Cancel Button
              AppButton(
                onPressed: () => Navigator.pop(context),
                text: 'Cancel',
                variant: ButtonVariant.outlined,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Attachments',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  onPressed: _addAttachment,
                  tooltip: 'Add Attachment',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_attachments.isEmpty)
              const Text(
                'No attachments added',
                style: TextStyle(color: Colors.grey),
              )
            else
              Column(
                children: _attachments.asMap().entries.map((entry) {
                  final index = entry.key;
                  final attachment = entry.value;
                  return ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(attachment),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removeAttachment(index),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _getPriorityIcon(String priority) {
    switch (priority) {
      case 'Low':
        return const Icon(Icons.arrow_downward, color: Colors.green, size: 16);
      case 'Medium':
        return const Icon(Icons.remove, color: Colors.orange, size: 16);
      case 'High':
        return const Icon(Icons.arrow_upward, color: Colors.red, size: 16);
      case 'Critical':
        return const Icon(Icons.warning, color: Colors.purple, size: 16);
      default:
        return const Icon(Icons.help, size: 16);
    }
  }
}