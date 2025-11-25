import 'dart:convert';
import 'package:smart_register/models/user.dart';
import 'package:smart_register/services/api_service.dart';

class UserService {
  final ApiService _apiService = ApiService();

  Future<List<User>> getUsers({
    int page = 1,
    int limit = 50,
    String? department,
    String? role,
    String? status,
  }) async {
    try {
      // Build query string manually since ApiService doesn't support queryParams
      final queryParams = <String>[];
      
      queryParams.add('page=$page');
      queryParams.add('limit=$limit');
      
      if (department != null && department.isNotEmpty && department != 'All') {
        queryParams.add('department=$department');
      }
      if (role != null && role.isNotEmpty && role != 'All') {
        queryParams.add('role=$role');
      }
      if (status != null && status.isNotEmpty && status != 'All') {
        queryParams.add('status=$status');
      }

      final queryString = queryParams.isNotEmpty ? '?${queryParams.join('&')}' : '';
      final endpoint = '/users$queryString';

      print('🔍 UserService: Fetching users from: $endpoint');

      final response = await _apiService.get(endpoint);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      print('📡 UserService: API Response status: ${response.statusCode}');
      print('📡 UserService: API Response keys: ${responseData.keys}');

      if (response.statusCode == 200 && responseData['success'] == true) {
        // Try different possible response structures
        final List<dynamic> data = responseData['users'] ?? responseData['data'] ?? [];
        print('📊 UserService: Found ${data.length} users in response');
        
        final users = data.map((item) {
          try {
            return User.fromJson(item);
          } catch (e) {
            print('❌ UserService: Error parsing user: $e');
            print('❌ UserService: Problematic user data: $item');
            rethrow;
          }
        }).toList();
        
        print('✅ UserService: Successfully parsed ${users.length} users');
        return users;
      } else {
        final errorMessage = responseData['message'] ?? 'Failed to load users. Status: ${response.statusCode}';
        print('❌ UserService: API Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ UserService: Exception: $e');
      throw Exception('Error loading users: $e');
    }
  }

  Future<User> getUserProfile() async {
    try {
      final response = await _apiService.get('/users/profile');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        return User.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to load user profile: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error loading user profile: $e');
    }
  }

  Future<User> updateUserProfile(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.put('/users/profile', userData);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        return User.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to update profile: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  Future<User> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.post('/users', userData);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 201 && responseData['success'] == true) {
        return User.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to create user: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      final response = await _apiService.delete('/users/$userId');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        return true;
      } else {
        throw Exception('Failed to delete user: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }
}