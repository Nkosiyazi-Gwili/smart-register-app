import 'dart:convert';
import 'package:smart_register/models/leave.dart';
import 'package:smart_register/services/api_service.dart';

class LeaveService {
  final ApiService _apiService = ApiService();

  Future<Leave> applyForLeave(Map<String, dynamic> leaveData) async {
    try {
      final response = await _apiService.post('/leaves', leaveData);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 201) {
        return Leave.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to apply for leave: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error applying for leave: $e');
    }
  }

  Future<List<Leave>> getMyLeaves() async {
    try {
      final response = await _apiService.get('/leaves/my-leaves');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((item) => Leave.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load leaves: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error loading leaves: $e');
    }
  }

  Future<List<Leave>> getPendingLeaves() async {
    try {
      final response = await _apiService.get('/leaves/pending');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((item) => Leave.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load pending leaves: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error loading pending leaves: $e');
    }
  }

  Future<Leave> approveLeave(String leaveId) async {
    try {
      final response = await _apiService.put('/leaves/$leaveId/approve', {});
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return Leave.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to approve leave: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error approving leave: $e');
    }
  }

  Future<Leave> rejectLeave(String leaveId, String reason) async {
    try {
      final response = await _apiService.put('/leaves/$leaveId/reject', {'reason': reason});
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return Leave.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to reject leave: ${responseData['message']}');
      }
    } catch (e) {
      throw Exception('Error rejecting leave: $e');
    }
  }
}