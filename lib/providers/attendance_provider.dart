import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:smart_register/models/attendance.dart';
import 'package:smart_register/services/api_service.dart';

class AttendanceProvider with ChangeNotifier {
  List<Attendance> _attendances = [];
  bool _isLoading = false;
  String? _error;

  List<Attendance> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get today's attendances
  List<Attendance> getTodayAttendances() {
    final now = DateTime.now();
    return _attendances.where((attendance) {
      return attendance.timestamp.year == now.year &&
             attendance.timestamp.month == now.month &&
             attendance.timestamp.day == now.day;
    }).toList();
  }

  // Load all attendances
  Future<void> loadAttendances() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().getAttendances();
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'] ?? [];
        _attendances = data.map((json) => Attendance.fromJson(json)).toList();
        _error = null;
      } else {
        _error = 'Failed to load attendances';
      }
    } catch (e) {
      _error = 'Error loading attendances: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load user attendances
  Future<void> loadUserAttendances(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService().getUserAttendances(userId);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'] ?? [];
        _attendances = data.map((json) => Attendance.fromJson(json)).toList();
        _error = null;
      } else {
        _error = 'Failed to load user attendances';
      }
    } catch (e) {
      _error = 'Error loading user attendances: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clock in with selfie
  Future<bool> clockIn({
    required String userId,
    required String selfieBase64,
    required double latitude,
    required double longitude,
    String? address,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attendanceData = {
        'user': userId,
        'type': 'in',
        'selfie': selfieBase64,
        'location': {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
        if (notes != null) 'notes': notes,
      };

      final response = await ApiService().clockIn(attendanceData);
      if (response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final newAttendance = Attendance.fromJson(responseData['data']);
        _attendances.insert(0, newAttendance);
        _error = null;
        return true;
      } else {
        _error = 'Failed to clock in';
        return false;
      }
    } catch (e) {
      _error = 'Error clocking in: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clock out
  Future<bool> clockOut({
    required String userId,
    required double latitude,
    required double longitude,
    String? address,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final attendanceData = {
        'user': userId,
        'type': 'out',
        'location': {
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        },
        if (notes != null) 'notes': notes,
      };

      final response = await ApiService().clockOut(attendanceData);
      if (response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final newAttendance = Attendance.fromJson(responseData['data']);
        _attendances.insert(0, newAttendance);
        _error = null;
        return true;
      } else {
        _error = 'Failed to clock out';
        return false;
      }
    } catch (e) {
      _error = 'Error clocking out: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get attendances by date range
  List<Attendance> getAttendancesByDateRange(DateTime start, DateTime end) {
    return _attendances.where((attendance) {
      return attendance.timestamp.isAfter(start) && attendance.timestamp.isBefore(end);
    }).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}