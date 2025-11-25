class AppConstants {
  static const String appName = 'Smart Register';
  static const String appVersion = '1.0.0';
  
  // API Base URL
  static const String baseUrl = 'https://smart-register-backend.vercel.app/api';
  
  // Authentication Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String getCurrentUserEndpoint = '/auth/me';
  static const String changePasswordEndpoint = '/auth/change-password';
  
  // Attendance Endpoints
  static const String clockInEndpoint = '/attendance/clock-in';
  static const String clockOutEndpoint = '/attendance/clock-out';
  static const String todayAttendanceEndpoint = '/attendance/today';
  static const String attendanceHistoryEndpoint = '/attendance/history';
  
  // Leave Management Endpoints
  static const String applyLeaveEndpoint = '/leave/apply';
  static const String myLeavesEndpoint = '/leave/my-leaves';
  static const String pendingLeavesEndpoint = '/leave/pending';
  static const String leaveActionEndpoint = '/leave'; // /leave/:id/action
  
  // User Management Endpoints
  static const String usersEndpoint = '/users';
  static const String userProfileEndpoint = '/users/profile';
  static const String createUserEndpoint = '/users';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  
  // App Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  
  // Location
  static const double officeLatitude = -6.2088; // Example: Jakarta
  static const double officeLongitude = 106.8456;
  static const double officeRadius = 100.0; // meters
  
  // Leave Types
  static const List<String> leaveTypes = [
    'Sick',
    'Vacation',
    'Personal',
    'Emergency',
    'Maternity',
    'Paternity'
  ];

 
  // Leave Status - match your backend enum
  static const List<String> leaveStatus = [
    'pending',
    'approved', 
    'rejected',
    'cancelled'
  ];
}