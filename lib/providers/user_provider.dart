import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUsers({
    String? department,
    String? role,
    String? status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 UserProvider: Loading users from API...');
      final userService = UserService();
      
      _users = await userService.getUsers(
        department: department,
        role: role,
        status: status,
      );
      
      print('✅ UserProvider: Successfully loaded ${_users.length} users');
      _error = null;
    } catch (e) {
      _error = 'Failed to load users: ${e.toString()}';
      print('❌ UserProvider: Error loading users: $e');
      
      // Fallback to mock data if API fails for development
      _users = _getMockUsers();
      print('🔄 UserProvider: Using ${_users.length} mock users as fallback');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserProfile(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 UserProvider: Updating user: ${user.fullName}');
      final userService = UserService();
      final updatedUser = await userService.updateUserProfile(user.toJson());
      
      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = updatedUser;
        print('✅ UserProvider: User updated successfully');
      }
      
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update user: ${e.toString()}';
      print('❌ UserProvider: Error updating user: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  Future<bool> createUser(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 UserProvider: Creating new user: ${user.fullName}');
      final userService = UserService();
      final newUser = await userService.createUser(user.toJson());
      
      _users.add(newUser);
      print('✅ UserProvider: User created successfully');
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create user: ${e.toString()}';
      print('❌ UserProvider: Error creating user: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 UserProvider: Deleting user: $userId');
      final userService = UserService();
      final success = await userService.deleteUser(userId);
      
      if (success) {
        _users.removeWhere((u) => u.id == userId);
        print('✅ UserProvider: User deleted successfully');
        _error = null;
        notifyListeners();
        return true;
      } else {
        throw Exception('Delete operation failed');
      }
    } catch (e) {
      _error = 'Failed to delete user: ${e.toString()}';
      print('❌ UserProvider: Error deleting user: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Mock data that matches your exact User model structure
  List<User> _getMockUsers() {
    return [
      User(
        id: '1',
        employeeId: 'EMP001',
        email: 'john.doe@company.com',
        firstName: 'John',
        lastName: 'Doe',
        role: 'Software Developer',
        department: 'IT',
        company: 'Tech Corp',
        position: 'Senior Developer',
        phone: '+1234567890',
        avatar: null,
        leaveBalance: LeaveBalance(
          vacation: 15,
          sick: 10,
          personal: 5,
          maternity: 0,
          paternity: 0,
        ),
        status: 'active',
        isActive: true,
        lastLogin: DateTime.now().subtract(const Duration(days: 2)),
        createdAt: DateTime(2023, 1, 15),
        updatedAt: DateTime.now(),
      ),
      User(
        id: '2',
        employeeId: 'EMP002',
        email: 'jane.smith@company.com',
        firstName: 'Jane',
        lastName: 'Smith',
        role: 'HR Manager',
        department: 'HR',
        company: 'Tech Corp',
        position: 'HR Manager',
        phone: '+1234567891',
        avatar: null,
        leaveBalance: LeaveBalance(
          vacation: 20,
          sick: 12,
          personal: 8,
          maternity: 0,
          paternity: 0,
        ),
        status: 'active',
        isActive: true,
        lastLogin: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime(2023, 2, 20),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}