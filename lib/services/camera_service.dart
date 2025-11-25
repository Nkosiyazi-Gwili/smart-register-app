import 'dart:io';
import 'dart:convert';
import 'package:camera/camera.dart';

class CameraService {
  late CameraController _controller;
  bool _isInitialized = false;

  CameraController get controller => _controller;
  bool get isInitialized => _isInitialized;

  // Initialize camera
  Future<void> initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller.initialize();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize camera: $e');
    }
  }

  // Take picture and convert to base64
  Future<String?> takePicture() async {
    if (!_isInitialized) {
      throw Exception('Camera not initialized');
    }

    try {
      final XFile file = await _controller.takePicture();
      
      // Read image file
      final imageBytes = await File(file.path).readAsBytes();
      
      // Convert to base64
      final base64Image = base64Encode(imageBytes);
      
      // Delete temporary file
      await File(file.path).delete();
      
      return base64Image;
    } catch (e) {
      throw Exception('Failed to take picture: $e');
    }
  }

  // Dispose camera controller
  void dispose() {
    _controller.dispose();
    _isInitialized = false;
  }
}