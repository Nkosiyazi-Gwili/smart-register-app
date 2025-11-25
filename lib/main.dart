import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_register/core/theme/app_theme.dart';

import 'navigation/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'package:smart_register/providers/company_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/leave_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => CompanyProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Register',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        initialRoute: '/splash',
        onGenerateRoute: AppRouter.generateRoute,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}