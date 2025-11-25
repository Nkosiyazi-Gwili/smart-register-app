import 'dart:convert';
import '../models/attendance.dart';
import './api_service.dart';
import 'package:smart_register/core/constants/app_constants.dart';

class AttendanceService {
  final ApiService _apiService = ApiService();

  Future<Attendance> clockIn(double latitude, double longitude, String locationName) async {
    final response = await _apiService.post(AppConstants.clockInEndpoint, {
      'latitude': latitude,
      'longitude': longitude,
      'location': locationName,
    });
    
    final responseData = json.decode(response.body);
    return Attendance.fromJson(responseData['data'] ?? responseData);
  }

  Future<Attendance> clockOut(double latitude, double longitude, String locationName) async {
    final response = await _apiService.post(AppConstants.clockOutEndpoint, {
      'latitude': latitude,
      'longitude': longitude,
      'location': locationName,
    });
    
    final responseData = json.decode(response.body);
    return Attendance.fromJson(responseData['data'] ?? responseData);
  }

  Future<Attendance?> getTodayAttendance() async {
    try {
      final response = await _apiService.get(AppConstants.todayAttendanceEndpoint);
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final data = responseData['data'] ?? responseData;
        return data != null ? Attendance.fromJson(data) : null;
      }
      return null;
    } catch (e) {
      // If no attendance record for today, return null
      return null;
    }
  }

  Future<List<Attendance>> getAttendanceHistory() async {
    final response = await _apiService.get(AppConstants.attendanceHistoryEndpoint);
    final responseData = json.decode(response.body);
    
    if (response.statusCode == 200) {
      // Handle different response formats
      final data = responseData['data'] ?? responseData['attendances'] ?? responseData;
      
      if (data is List) {
        return data.map((item) => Attendance.fromJson(item)).toList();
      }
    }
    
    return [];
  }

  // Additional method to get user's attendance records
  Future<List<Attendance>> getUserAttendances(String userId) async {
    try {
      final response = await _apiService.get('${AppConstants.attendanceHistoryEndpoint}/user/$userId');
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        final data = responseData['data'] ?? responseData['attendances'] ?? [];
        if (data is List) {
          return data.map((item) => Attendance.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}