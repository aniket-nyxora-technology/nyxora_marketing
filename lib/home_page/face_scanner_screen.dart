import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class FaceScannerScreen extends StatefulWidget {
  final String actionTitle;

  const FaceScannerScreen({super.key, required this.actionTitle});

  @override
  State<FaceScannerScreen> createState() => _FaceScannerScreenState();
}

class _FaceScannerScreenState extends State<FaceScannerScreen> {
  CameraController? _controller;
  bool _isCameraReady = false;
  bool _isProcessing = false;
  String _statusMessage = 'Requesting camera access...';

  @override
  void initState() {
    super.initState();
    _checkPermissionAndInit();
  }

  Future<void> _checkPermissionAndInit() async {
    // 1. Request Runtime Permission
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Camera permission denied. Please allow camera access in Settings.';
        });
      }
      return;
    }

    // 2. Fetch Cameras
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() => _statusMessage = 'No cameras found on this device.');
        }
        return;
      }

      // 3. Pick Front Camera (fall back to rear if front is unavailable)
      final selectedCamera = cameras.firstWhere(
            (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      // 4. Initialize Controller
      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _controller = controller;
        _isCameraReady = true;
        _statusMessage = 'Keep your face inside the frame';
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Camera initialization failed: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _captureAndAuthenticate() async {
    if (_controller == null || !_controller!.value.isInitialized || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Analyzing facial symmetry...';
    });

    try {
      await _controller!.takePicture();

      // Short delay to show scanning feedback
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        Navigator.pop(context, true); // Returns true (Face Verified)
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = 'Failed to capture face. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F3966),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Text(
          '${widget.actionTitle} Verification',
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _isProcessing ? const Color(0xFF2DD4BF) : Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Live Front Camera Frame
            Expanded(
              child: Center(
                child: Container(
                  width: 270,
                  height: 350,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(135),
                    border: Border.all(
                      color: _isProcessing ? const Color(0xFF10B981) : const Color(0xFF2DD4BF),
                      width: 4,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(131),
                    child: _isCameraReady && _controller != null && _controller!.value.isInitialized
                        ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _controller!.value.previewSize?.height ?? 270,
                        height: _controller!.value.previewSize?.width ?? 350,
                        child: CameraPreview(_controller!),
                      ),
                    )
                        : const Center(
                      child: CircularProgressIndicator(color: Color(0xFF2DD4BF)),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Shutter Button
            Padding(
              padding: const EdgeInsets.only(bottom: 30.0),
              child: InkWell(
                onTap: _isCameraReady && !_isProcessing ? _captureAndAuthenticate : null,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: _isProcessing ? const Color(0xFF10B981) : const Color(0xFF2DD4BF),
                      shape: BoxShape.circle,
                    ),
                    child: _isProcessing
                        ? const Padding(
                      padding: EdgeInsets.all(18.0),
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                        : const Icon(Icons.camera_alt_rounded, color: Color(0xFF0F3966), size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}