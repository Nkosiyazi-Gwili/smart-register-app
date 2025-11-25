import 'package:flutter/foundation.dart';
import 'package:smart_register/models/user.dart';
import 'package:smart_register/services/auth_service.dart';
import 'package:smart_register/utils/storage.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Login method
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await AuthService().login(email, password);
      
      if (result['success'] == true) {
        _user = result['user'];
        _error = null;
        return true;
      } else {
        _error = result['message'];
        return false;
      }
    } catch (e) {
      _error = 'Login failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if user is logged in
  Future<bool> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await Storage.getToken();
      if (token != null) {
        _user = await AuthService().getCurrentUser();
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to check auth status: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateProfile(User updatedUser) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Implement update profile logic here
      // This is a placeholder - you'll need to create this method in AuthService
      await Future.delayed(const Duration(milliseconds: 500));
      
      _user = updatedUser;
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to update profile: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout method
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await AuthService().logout();
      _user = null;
      _error = null;
    } catch (e) {
      _error = 'Logout failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}