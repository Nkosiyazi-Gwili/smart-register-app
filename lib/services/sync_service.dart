import '../models/attendance.dart';
import '../models/leave.dart';
import './api_service.dart';
import './storage_service.dart';

class SyncService {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<bool> syncAttendanceData(List<Attendance> attendanceRecords) async {
    try {
      for (final record in attendanceRecords) {
        await _apiService.post('/attendance/sync', record.toJson());
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> syncLeaveData(List<Leave> leaveApplications) async {
    try {
      for (final leave in leaveApplications) {
        await _apiService.post('/leave/sync', leave.toJson());
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> checkConnectivity() async {
    try {
      await _apiService.get('/health');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Object> getSyncStatus() async {
    try {
      final response = await _apiService.get('/sync/status');
      return response;
    } catch (e) {
      return {'lastSync': null, 'pendingRecords': 0};
    }
  }
}