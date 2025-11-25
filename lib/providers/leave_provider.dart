import 'package:flutter/foundation.dart';
import 'package:smart_register/models/leave.dart';
import 'package:smart_register/services/leave_service.dart';

class LeaveProvider with ChangeNotifier {
  List<Leave> _leaveApplications = [];
  bool _isLoading = false;
  String? _error;

  List<Leave> get leaveApplications => _leaveApplications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get pending leaves
  List<Leave> get pendingLeaves => _leaveApplications.where((leave) => leave.status == 'pending').toList();

  // Load all leave applications
  Future<void> loadLeaveApplications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final leaveService = LeaveService();
      _leaveApplications = await leaveService.getMyLeaves();
      _error = null;
    } catch (e) {
      _error = 'Error loading leave applications: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Apply for leave
  Future<bool> applyForLeave(Leave leave) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final leaveService = LeaveService();
      final newLeave = await leaveService.applyForLeave(leave.toJson());
      _leaveApplications.add(newLeave);
      _error = null;
      return true;
    } catch (e) {
      _error = 'Error applying for leave: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update leave status
  Future<bool> updateLeaveStatus(String leaveId, String status, String comments) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final leaveService = LeaveService();
      Leave updatedLeave;

      if (status == 'Approved') {
        updatedLeave = await leaveService.approveLeave(leaveId);
      } else {
        updatedLeave = await leaveService.rejectLeave(leaveId, comments);
      }

      final index = _leaveApplications.indexWhere((leave) => leave.id == leaveId);
      if (index != -1) {
        _leaveApplications[index] = updatedLeave;
      }
      _error = null;
      return true;
    } catch (e) {
      _error = 'Error updating leave status: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cancel leave application
  Future<bool> cancelLeaveApplication(String leaveId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Remove from local list immediately for better UX
      _leaveApplications.removeWhere((leave) => leave.id == leaveId);
      notifyListeners();

      // If you have a backend API, implement the actual cancellation here
      // For now, we'll just simulate a successful cancellation
      await Future.delayed(const Duration(milliseconds: 500));
      
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to cancel leave application: $e';
      // Re-load from server to restore the correct state
      await loadLeaveApplications();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get leave by ID
  Leave? getLeaveById(String id) {
    try {
      return _leaveApplications.firstWhere((leave) => leave.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}