import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_register/providers/attendance_provider.dart';
import 'package:smart_register/services/camera_service.dart';

class ClockInScreen extends StatefulWidget {
  const ClockInScreen({super.key});

  @override
  State<ClockInScreen> createState() => _ClockInScreenState();
}

class _ClockInScreenState extends State<ClockInScreen> {
  final CameraService _cameraService = CameraService();
  bool _isTakingSelfie = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.initializeCamera();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    }
  }

  Future<void> _clockInWithSelfie() async {
    setState(() {
      _isTakingSelfie = true;
    });

    try {
      // Get current location
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Take selfie
      final selfieBase64 = await _cameraService.takePicture();
      
      if (selfieBase64 != null) {
        final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
        
        // Clock in with selfie and location
        final success = await attendanceProvider.clockIn(
          userId: 'current_user_id', // Replace with actual user ID
          selfieBase64: selfieBase64,
          latitude: position.latitude,
          longitude: position.longitude,
          address: 'Current Location',
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Clocked in successfully!')),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(attendanceProvider.error ?? 'Failed to clock in')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clock in: $e')),
      );
    } finally {
      setState(() {
        _isTakingSelfie = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clock In')),
      body: Column(
        children: [
          if (_cameraService.isInitialized)
            Expanded(
              child: CameraPreview(_cameraService.controller),
            )
          else
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _isTakingSelfie ? null : _clockInWithSelfie,
              child: _isTakingSelfie 
                  ? const CircularProgressIndicator()
                  : const Text('Take Selfie & Clock In'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }
}