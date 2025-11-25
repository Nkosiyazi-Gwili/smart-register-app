import 'dart:convert';
import 'package:smart_register/models/user.dart';
import 'package:smart_register/services/api_service.dart';
import 'package:smart_register/utils/storage.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final token = responseData['token'];
        final userData = responseData['user'];
        
        await Storage.setToken(token);
        await Storage.setUser(json.encode(userData));
        
        return {
          'success': true,
          'user': User.fromJson(userData),
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Login error: $e',
      };
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.get('/auth/me');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return User.fromJson(responseData['user'] ?? responseData);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user data');
      }
    } catch (e) {
      throw Exception('Failed to get current user: $e');
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await _apiService.put('/auth/change-password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });

      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return responseData['success'] ?? false;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }

  Future<void> logout() async {
    await Storage.clearToken();
    await Storage.clearUser();
  }
}