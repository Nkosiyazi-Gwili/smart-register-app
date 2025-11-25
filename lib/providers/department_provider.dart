import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:smart_register/models/department.dart';
import 'package:smart_register/services/api_service.dart';

class DepartmentProvider with ChangeNotifier {
  List<Department> _departments = [];
  bool _isLoading = false;
  String? _error;

  List<Department> get departments => _departments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all departments
  Future<void> loadDepartments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().getDepartments();
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = responseData['data'] ?? [];
        _departments = data.map((json) => Department.fromJson(json)).toList();
        _error = null;
      } else {
        _error = 'Failed to load departments';
      }
    } catch (e) {
      _error = 'Error loading departments: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new department
  Future<bool> createDepartment(Department department) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().createDepartment(department.toJson());
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 201) {
        final newDepartment = Department.fromJson(responseData['data'] ?? responseData);
        _departments.add(newDepartment);
        _error = null;
        return true;
      } else {
        _error = 'Failed to create department';
        return false;
      }
    } catch (e) {
      _error = 'Error creating department: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update department
  Future<bool> updateDepartment(Department department) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().updateDepartment(department.id, department.toJson());
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final updatedDepartment = Department.fromJson(responseData['data'] ?? responseData);
        final index = _departments.indexWhere((dept) => dept.id == department.id);
        if (index != -1) {
          _departments[index] = updatedDepartment;
        }
        _error = null;
        return true;
      } else {
        _error = 'Failed to update department';
        return false;
      }
    } catch (e) {
      _error = 'Error updating department: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete department
  Future<bool> deleteDepartment(String departmentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().deleteDepartment(departmentId);
      
      if (response.statusCode == 200) {
        _departments.removeWhere((dept) => dept.id == departmentId);
        _error = null;
        return true;
      } else {
        _error = 'Failed to delete department';
        return false;
      }
    } catch (e) {
      _error = 'Error deleting department: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get department by ID
  Department? getDepartmentById(String id) {
    try {
      return _departments.firstWhere((dept) => dept.id == id);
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