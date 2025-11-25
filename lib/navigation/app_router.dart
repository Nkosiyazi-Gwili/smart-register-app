import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/attendance/attendance_screen.dart';
import '../screens/attendance/clock_in_screen.dart';
import '../screens/attendance/timesheet_screen.dart';
import '../screens/leave/leave_screen.dart';
import '../screens/leave/apply_leave_screen.dart';
import '../screens/leave/leave_schedule_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/user_management.dart';
import '../screens/admin/department_management.dart';
import '../screens/admin/leave_management.dart';
import '../screens/support/report_issue_screen.dart';
import '../screens/support/issues_list_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/splash':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case '/attendance':
        return MaterialPageRoute(builder: (_) => const AttendanceScreen());
      case '/clock-in':
        return MaterialPageRoute(builder: (_) => const ClockInScreen());
      case '/timesheet':
        return MaterialPageRoute(builder: (_) => const TimesheetScreen());
      case '/leave':
        return MaterialPageRoute(builder: (_) => const LeaveScreen());
      case '/apply-leave':
        return MaterialPageRoute(builder: (_) => const ApplyLeaveScreen());
      case '/leave-schedule':
        return MaterialPageRoute(builder: (_) => const LeaveScheduleScreen());
      case '/admin':
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      case '/user-management':
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());
      case '/department-management':
        return MaterialPageRoute(builder: (_) => const DepartmentManagementScreen());
      case '/leave-management':
        return MaterialPageRoute(builder: (_) => const LeaveManagementScreen());
      case '/report-issue':
        return MaterialPageRoute(builder: (_) => const ReportIssueScreen());
      case '/issues-list':
        return MaterialPageRoute(builder: (_) => const IssuesListScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}