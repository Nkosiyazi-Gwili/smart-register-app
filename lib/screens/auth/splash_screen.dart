import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    print('🚀 SplashScreen initState called');
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      print('🔄 Starting auth check...');
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      print('🔐 Calling checkAuthStatus...');
      
      final isLoggedIn = await authProvider.checkAuthStatus();
      print('✅ Auth check completed. isLoggedIn: $isLoggedIn');
      
      await Future.delayed(const Duration(seconds: 2));
      print('⏰ Delay completed');

      if (mounted) {
        print('🎯 Navigating to: ${isLoggedIn ? '/dashboard' : '/login'}');
        Navigator.pushReplacementNamed(
          context,
          isLoggedIn ? '/dashboard' : '/login',
        );
      }
    } catch (e) {
      print('❌ ERROR in _checkAuthStatus: $e');
      if (mounted) {
        print('🎯 Navigating to login due to error');
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 SplashScreen building UI');
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.work_outline,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              'Smart Register',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Employee Management System',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}