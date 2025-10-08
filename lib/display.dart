import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  final List<CameraDescription> cameras;
  const HomePage({super.key, required this.cameras});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>with WidgetsBindingObserver {
  late CameraController _controller;
  bool isButtonPress = false;
  bool _isCameraInitialized = false;
  String? _errorMessage;
  String? _lastCapturedImagePath; // Store the last captured image path

  @override
  void initState() {
    super.initState();
    initializeCamera();
    WidgetsBinding.instance.addObserver(this);
  }

  
  
  // ignore: override_on_non_overriding_member
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reinitialize camera when returning from gallery
      initializeCamera();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_isCameraInitialized) {
        _controller.dispose();
        _isCameraInitialized = false;
      }
    }
  }

  Future<void> initializeCamera() async {
    try {
      List<CameraDescription> cameras = await availableCameras();

      if (cameras.isEmpty) {
        setState(() {
          _errorMessage = "No cameras found.";
        });
        return;
      }

      _controller = CameraController(
        cameras[0],
        ResolutionPreset.high,
      );

      await _controller.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Camera initialization failed: $e';
      });
    }
  }

  @override
  void dispose() {
    if (_isCameraInitialized) {
      _controller.dispose();
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> saveImage() async {
    if (!_isCameraInitialized || !_controller.value.isInitialized) return;

    try {
      await _controller.setFlashMode(FlashMode.auto);
      XFile picture = await _controller.takePicture();

      await Gal.putImage(picture.path);

      final directory = await getApplicationDocumentsDirectory();
      final newPath =
          '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File newImage = await File(picture.path).copy(newPath);

      setState(() {
        _lastCapturedImagePath = newImage.path; // Update last captured image
      });
    } on CameraException catch (e) {
      debugPrint('Error occurred while taking picture: $e');
    }
  }

  void _openGallery() {
    OpenFile.open("/storage/emulated/0/DCIM/");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _errorMessage != null
            ? Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
              )
            : Stack(
                children: [
                  if (_isCameraInitialized)
                    Positioned.fill(
                      child: CameraPreview(_controller),
                    )
                  else
                    const Center(child: CircularProgressIndicator()),

                  // Bottom Controls (Capture Button & Gallery Thumbnail)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(
                                width: 80), // Empty space to balance UI

                            // Centered Capture Button
                            Expanded(
                              child: Align(
                                alignment: Alignment.center,
                                child: GestureDetector(
                                  onTapDown: (_) {
                                    setState(() {
                                      isButtonPress = true;
                                    });
                                  },
                                  onTapUp: (_) {
                                    setState(() {
                                      isButtonPress = false;
                                    });
                                  },
                                  onTap: saveImage,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isButtonPress
                                          ? Colors.blue
                                          : Colors.white,
                                      border: Border.all(
                                        color: Colors.grey,
                                        width: 2.0,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.camera_outlined,
                                      size: 70,
                                      color: isButtonPress
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Gallery Thumbnail (Aligned Right)
                            GestureDetector(
                              onTap: _openGallery, // Open gallery when tapped
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle, // Make it rounded
                                  color: Colors.grey[
                                      300], // Placeholder color if no image
                                  image: _lastCapturedImagePath != null
                                      ? DecorationImage(
                                          image: FileImage(File(
                                              _lastCapturedImagePath!)), // Show last captured image
                                          fit: BoxFit.cover,
                                        )
                                      : null, // No image initially
                                ),
                                child: _lastCapturedImagePath == null
                                    ? const Icon(
                                        // Show icon if no image
                                        Icons.photo_library,
                                        size: 40,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
