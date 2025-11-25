// services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smart_register/utils/storage.dart';

class ApiService {
  static const String baseUrl = 'https://smart-register-backend.vercel.app/api';
  
  // Timeout duration
  static const Duration timeoutDuration = Duration(seconds: 30);

  // Helper method to get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final token = await Storage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // GET request with better error handling
  Future<http.Response> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      ).timeout(timeoutDuration);
      
      _logRequest('GET', '$baseUrl$endpoint', null, response);
      return response;
    } catch (e) {
      print('GET Request Error: $e');
      rethrow;
    }
  }

  // POST request with better error handling
  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      ).timeout(timeoutDuration);
      
      _logRequest('POST', '$baseUrl$endpoint', data, response);
      return response;
    } catch (e) {
      print('POST Request Error: $e');
      rethrow;
    }
  }

  // PUT request with better error handling
  Future<http.Response> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      ).timeout(timeoutDuration);
      
      _logRequest('PUT', '$baseUrl$endpoint', data, response);
      return response;
    } catch (e) {
      print('PUT Request Error: $e');
      rethrow;
    }
  }

  // DELETE request with better error handling
  Future<http.Response> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      ).timeout(timeoutDuration);
      
      _logRequest('DELETE', '$baseUrl$endpoint', null, response);
      return response;
    } catch (e) {
      print('DELETE Request Error: $e');
      rethrow;
    }
  }

  // Helper method to log requests for debugging
  void _logRequest(String method, String url, dynamic data, http.Response response) {
    print('''
🚀 API Request:
   Method: $method
   URL: $url
   Data: ${data != null ? jsonEncode(data) : 'No Data'}
   Status: ${response.statusCode}
   Response: ${response.body.length > 200 ? '${response.body.substring(0, 200)}...' : response.body}
''');
  }

  // Department endpoints
  Future<http.Response> getDepartments() async {
    return await get('/departments');
  }

  Future<http.Response> getDepartment(String id) async {
    return await get('/departments/$id');
  }

  Future<http.Response> createDepartment(Map<String, dynamic> data) async {
    return await post('/departments', data);
  }

  Future<http.Response> updateDepartment(String id, Map<String, dynamic> data) async {
    return await put('/departments/$id', data);
  }

  Future<http.Response> deleteDepartment(String id) async {
    return await delete('/departments/$id');
  }

  // Company endpoints
  Future<http.Response> getCompanies() async {
    return await get('/companies');
  }

  Future<http.Response> getCompany(String id) async {
    return await get('/companies/$id');
  }

  Future<http.Response> createCompany(Map<String, dynamic> data) async {
    return await post('/companies', data);
  }

  Future<http.Response> updateCompany(String id, Map<String, dynamic> data) async {
    return await put('/companies/$id', data);
  }

  Future<http.Response> deleteCompany(String id) async {
    return await delete('/companies/$id');
  }

  // Attendance endpoints
  Future<http.Response> getAttendances() async {
    return await get('/attendances');
  }

  Future<http.Response> getUserAttendances(String userId) async {
    return await get('/attendances/user/$userId');
  }

  Future<http.Response> clockIn(Map<String, dynamic> data) async {
    return await post('/attendances/clock-in', data);
  }

  Future<http.Response> clockOut(Map<String, dynamic> data) async {
    return await post('/attendances/clock-out', data);
  }

  Future<http.Response> updateAttendance(String id, Map<String, dynamic> data) async {
    return await put('/attendances/$id', data);
  }

  Future<http.Response> approveAttendance(String id) async {
    return await post('/attendances/$id/approve', {});
  }

  Future<http.Response> rejectAttendance(String id, String reason) async {
    return await post('/attendances/$id/reject', {'reason': reason});
  }
}