// screens/dashboard/tabs/attendance_tab.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:camera/camera.dart';
import 'package:smart_register/providers/attendance_provider.dart';
import 'package:smart_register/providers/company_provider.dart';
import 'package:smart_register/models/attendance.dart';
import 'package:smart_register/models/company.dart';
import 'package:smart_register/widgets/common/loading_indicator.dart';

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key});

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();
  bool _isTakingSelfie = false;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  Position? _currentPosition;
  String? _currentAddress;
  bool _isWithinRadius = false;
  double? _distanceFromOffice;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _initializeCamera();
    _getCurrentLocation();
    _loadAttendanceData();
  }

  @override
  void dispose() {
    _timer.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras!.first,
          ResolutionPreset.medium,
        );
        await _cameraController!.initialize();
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError('Location services are disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('Location permissions denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showError('Location permissions permanently denied');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      _checkLocationRadius();
      _reverseGeocode(position);
    } catch (e) {
      _showError('Error getting location: $e');
    }
  }

  void _checkLocationRadius() {
    final companyProvider = Provider.of<CompanyProvider>(context, listen: false);
    final company = companyProvider.company;

    if (company != null && _currentPosition != null) {
      final distance = _calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        company.latitude,
        company.longitude,
      );

      setState(() {
        _distanceFromOffice = distance;
        _isWithinRadius = distance <= company.radius;
      });

      if (!_isWithinRadius) {
        _showWarning(
            'You are ${distance.toStringAsFixed(0)}m away from workplace. Must be within ${company.radius}m');
      }
    }
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000; // meters

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }

  Future<void> _reverseGeocode(Position position) async {
    // Mock reverse geocoding - in real app, use Google Maps API
    final companyProvider = Provider.of<CompanyProvider>(context, listen: false);
    final company = companyProvider.company;

    if (company != null &&
        _calculateDistance(
              position.latitude,
              position.longitude,
              company.latitude,
              company.longitude,
            ) <=
            company.radius) {
      setState(() {
        _currentAddress = company.address;
      });
    } else {
      setState(() {
        _currentAddress =
            'Location: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      });
    }
  }

  Future<void> _loadAttendanceData() async {
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);
    await attendanceProvider.loadAttendances();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  bool _canClockIn(List<Attendance> todayAttendances) {
    if (todayAttendances.isEmpty) return true;
    final lastAttendance = todayAttendances.first;
    return lastAttendance.isClockOut;
  }

  bool _canClockOut(List<Attendance> todayAttendances) {
    if (todayAttendances.isEmpty) return false;
    final lastAttendance = todayAttendances.first;
    return lastAttendance.isClockIn;
  }

  String _getCurrentStatus(List<Attendance> todayAttendances) {
    if (todayAttendances.isEmpty) return 'out';
    final lastAttendance = todayAttendances.first;
    return lastAttendance.isClockIn ? 'in' : 'out';
  }

  Future<void> _handlePunch() async {
    if (!_isWithinRadius) {
      final companyProvider = Provider.of<CompanyProvider>(context, listen: false);
      final company = companyProvider.company;
      _showError(
          'You must be within ${company?.radius ?? 50}m of workplace to check in/out');
      return;
    }

    if (_currentPosition == null) {
      _showError('Unable to verify your location');
      return;
    }

    setState(() {
      _isTakingSelfie = true;
    });
  }

  Future<String?> _captureSelfie() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return null;
    }

    try {
      final image = await _cameraController!.takePicture();
      // Convert image to base64 or upload to server
      // For now, return a placeholder
      return 'selfie_captured';
    } catch (e) {
      print('Error capturing selfie: $e');
      return null;
    }
  }

  Future<void> _confirmSelfie() async {
    try {
      final selfie = await _captureSelfie();
      
      if (selfie == null) {
        _showError('Failed to capture selfie');
        return;
      }

      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
      final todayAttendances = attendanceProvider.getTodayAttendances();
      final isClockIn = _canClockIn(todayAttendances);

      final success = isClockIn
          ? await attendanceProvider.clockIn(
              userId: 'current_user_id', // Replace with actual user ID
              selfieBase64: selfie,
              latitude: _currentPosition!.latitude,
              longitude: _currentPosition!.longitude,
              address: _currentAddress,
            )
          : await attendanceProvider.clockOut(
              userId: 'current_user_id', // Replace with actual user ID
              latitude: _currentPosition!.latitude,
              longitude: _currentPosition!.longitude,
              address: _currentAddress,
            );

      if (success) {
        _showSuccess(
            'Successfully checked ${isClockIn ? 'in' : 'out'} at ${DateFormat('HH:mm').format(DateTime.now())}');
        await _loadAttendanceData();
      } else {
        _showError(attendanceProvider.error ?? 'Failed to check ${isClockIn ? 'in' : 'out'}');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        _isTakingSelfie = false;
      });
    }
  }

  void _cancelSelfie() {
    setState(() {
      _isTakingSelfie = false;
    });
    _showWarning('Selfie capture cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final companyProvider = Provider.of<CompanyProvider>(context);
    final todayAttendances = attendanceProvider.getTodayAttendances();
    final currentStatus = _getCurrentStatus(todayAttendances);
    final canClockIn = _canClockIn(todayAttendances);
    final canClockOut = _canClockOut(todayAttendances);

    return Stack(
      children: [
        _buildAttendanceContent(
            attendanceProvider, companyProvider.company, todayAttendances, currentStatus, canClockIn, canClockOut),
        if (_isTakingSelfie) _buildSelfieModal(currentStatus),
      ],
    );
  }

  Widget _buildAttendanceContent(
    AttendanceProvider attendanceProvider,
    Company? company,
    List<Attendance> todayAttendances,
    String currentStatus,
    bool canClockIn,
    bool canClockOut,
  ) {
    if (attendanceProvider.isLoading) {
      return const LoadingIndicator(message: 'Loading attendance data...');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Current Time Card
          _buildTimeCard(),

          const SizedBox(height: 16),

          // Location Status
          if (company != null) _buildLocationCard(company),

          const SizedBox(height: 16),

          // Punch Button
          _buildPunchButton(currentStatus, canClockIn, canClockOut),

          const SizedBox(height: 16),

          // Today's Summary
          _buildTodaySummary(todayAttendances),

          const SizedBox(height: 16),

          // Recent Activity
          _buildRecentActivity(attendanceProvider.attendances),
        ],
      ),
    );
  }

  Widget _buildTimeCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Current Time',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('HH:mm:ss').format(_currentTime),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(_currentTime),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(Company company) {
    return Card(
      elevation: 2,
      color: _isWithinRadius ? Colors.green[50] : Colors.red[50],
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: _isWithinRadius ? Colors.green[200]! : Colors.red[200]!,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _isWithinRadius ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isWithinRadius ? 'Within Work Area' : 'Outside Work Area',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${company.name} • Radius: ${company.radius}m',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _getCurrentLocation,
              icon: const Icon(Icons.refresh, size: 20),
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPunchButton(String currentStatus, bool canClockIn, bool canClockOut) {
    final isEnabled = (canClockIn || canClockOut) && _isWithinRadius;
    final buttonColor = canClockIn ? Colors.green : Colors.red;
    final buttonText = canClockIn ? 'Check In' : 'Check Out';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: isEnabled ? _handlePunch : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(buttonText),
            ),
            const SizedBox(height: 12),
            Text(
              'You are currently ${currentStatus == 'in' ? 'checked in' : 'checked out'}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            if (_currentAddress != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentAddress!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySummary(List<Attendance> todayAttendances) {
    final clockIn = todayAttendances.firstWhere(
      (att) => att.isClockIn,
      orElse: () => Attendance(
        id: '',
        userId: '',
        type: 'in',
        timestamp: DateTime.now(),
        status: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    final clockOut = todayAttendances.firstWhere(
      (att) => att.isClockOut,
      orElse: () => Attendance(
        id: '',
        userId: '',
        type: 'out',
        timestamp: DateTime.now(),
        status: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Summary",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTimeCardItem(
                    'Check In',
                    clockIn.timestamp,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimeCardItem(
                    'Check Out',
                    clockOut.timestamp,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCardItem(String title, DateTime time, Color color) {
    final hasTime = time.year != DateTime.now().year; // Simple check if time is valid

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            hasTime ? DateFormat('HH:mm').format(time) : '--:--',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(List<Attendance> attendances) {
    final recentAttendances = attendances.take(5).toList();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (recentAttendances.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No attendance records yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ...recentAttendances.map((attendance) => _buildAttendanceItem(attendance)),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceItem(Attendance attendance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: attendance.isClockIn ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      attendance.typeDisplay,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (attendance.hasSelfie) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: const DecorationImage(
                            image: AssetImage('assets/placeholder_selfie.png'), // Add a placeholder
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  attendance.location?.address ?? 'Unknown Location',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('HH:mm').format(attendance.timestamp),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 2),
              Text(
                attendance.location?.address != null
                    ? attendance.location!.address!.split(',').first
                    : '',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelfieModal(String currentStatus) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _cancelSelfie,
                    icon: const Icon(Icons.close, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),

            // Camera Preview
            Expanded(
              child: _cameraController != null && _cameraController!.value.isInitialized
                  ? CameraPreview(_cameraController!)
                  : const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    currentStatus == 'out' ? 'Check In' : 'Check Out',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Position your face in the frame',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _confirmSelfie,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}