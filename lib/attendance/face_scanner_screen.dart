import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceScannerScreen extends StatefulWidget {
  final String actionTitle; // 'Punch In' or 'Punch Out'

  const FaceScannerScreen({super.key, required this.actionTitle});

  @override
  State<FaceScannerScreen> createState() => _FaceScannerScreenState();
}

class _FaceScannerScreenState extends State<FaceScannerScreen> {
  CameraController? _controller;
  late final FaceDetector _faceDetector;
  CameraDescription? _cameraDescription;

  bool _isCameraReady = false;
  bool _isDetecting = false;
  bool _isProcessingSuccess = false;

  // 3-Blink Adaptive State Machine
  static const int _requiredBlinks = 3;
  int _blinkCount = 0;
  bool _eyesCurrentlyClosed = false;
  DateTime? _lastBlinkTimestamp;
  String _statusMessage = 'Requesting camera access...';

  @override
  void initState() {
    super.initState();

    // Enable landmarks to verify a FULL face (both eyes, nose, mouth)
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableLandmarks: true, // Required to check full face presence
        minFaceSize: 0.30,
        performanceMode: FaceDetectorMode.fast,
      ),
    );

    _checkPermissionAndInit();
  }

  Future<void> _checkPermissionAndInit() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Camera permission denied. Allow access in Settings.';
        });
      }
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _statusMessage = 'No cameras found on device.');
        return;
      }

      _cameraDescription = cameras.firstWhere(
            (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        _cameraDescription!,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _controller = controller;
        _isCameraReady = true;
        _statusMessage = 'Fit your full face inside the oval';
      });

      _startStream();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'Camera error: $e');
      }
    }
  }

  void _startStream() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    _controller!.startImageStream((CameraImage image) {
      if (_isDetecting || _isProcessingSuccess) return;
      _isDetecting = true;

      _processCameraImage(image).then((_) {
        _isDetecting = false;
      }).catchError((_) {
        _isDetecting = false;
      });
    });
  }

  // Validates all necessary facial landmarks exist and face is looking straight
  bool _isFullFaceVisible(Face face) {
    // 1. Landmark verification: Both eyes, nose base, and mouth points must be identified
    final leftEyeLandmark = face.landmarks[FaceLandmarkType.leftEye];
    final rightEyeLandmark = face.landmarks[FaceLandmarkType.rightEye];
    final noseBase = face.landmarks[FaceLandmarkType.noseBase];
    final bottomMouth = face.landmarks[FaceLandmarkType.bottomMouth];
    final leftMouth = face.landmarks[FaceLandmarkType.leftMouth];
    final rightMouth = face.landmarks[FaceLandmarkType.rightMouth];

    if (leftEyeLandmark == null ||
        rightEyeLandmark == null ||
        noseBase == null ||
        (bottomMouth == null && (leftMouth == null || rightMouth == null))) {
      return false; // Half face / cut off
    }

    // 2. Head angle verification: Disallow tilted or turned side profiles (max 18 degrees tolerance)
    final double? headEulerY = face.headEulerAngleY; // Left/Right turn
    final double? headEulerZ = face.headEulerAngleZ; // Tilt

    if (headEulerY != null && headEulerY.abs() > 18) return false;
    if (headEulerZ != null && headEulerZ.abs() > 18) return false;

    return true;
  }

  Future<void> _processCameraImage(CameraImage image) async {
    final inputImage = _buildInputImageFromCamera(image);
    if (inputImage == null) return;

    final List<Face> faces = await _faceDetector.processImage(inputImage);

    if (!mounted || _isProcessingSuccess) return;

    if (faces.isEmpty) {
      setState(() {
        _statusMessage = 'No face detected. Look directly at camera.';
      });
      return;
    }

    if (faces.length > 1) {
      setState(() {
        _statusMessage = 'Multiple faces detected! Only 1 person allowed.';
      });
      return;
    }

    final Face face = faces.first;

    // Reject half face or side profiles immediately
    if (!_isFullFaceVisible(face)) {
      setState(() {
        _statusMessage = 'Show your FULL face directly to the camera.';
      });
      return;
    }

    final double? leftEye = face.leftEyeOpenProbability;
    final double? rightEye = face.rightEyeOpenProbability;

    if (leftEye == null || rightEye == null) {
      setState(() {
        _statusMessage = 'Ensure direct lighting on both eyes.';
      });
      return;
    }

    final double avgEyeOpen = (leftEye + rightEye) / 2.0;
    final now = DateTime.now();

    // Both eyes must participate in the blink to avoid wink/half-face cheating
    final bool isEyesClosed = avgEyeOpen <= 0.30 && leftEye <= 0.35 && rightEye <= 0.35;
    final bool isEyesOpen = avgEyeOpen >= 0.65 && leftEye >= 0.55 && rightEye >= 0.55;

    if (!_eyesCurrentlyClosed) {
      if (isEyesClosed) {
        _eyesCurrentlyClosed = true;
      } else {
        setState(() {
          _statusMessage = 'Blink your eyes: $_blinkCount/$_requiredBlinks completed';
        });
      }
    } else {
      if (isEyesOpen) {
        if (_lastBlinkTimestamp == null ||
            now.difference(_lastBlinkTimestamp!).inMilliseconds > 250) {
          _eyesCurrentlyClosed = false;
          _blinkCount++;
          _lastBlinkTimestamp = now;

          setState(() {
            _statusMessage = 'Blink registered! ($_blinkCount/$_requiredBlinks)';
          });

          if (_blinkCount >= _requiredBlinks) {
            _onVerificationComplete();
          }
        }
      }
    }
  }

  InputImage? _buildInputImageFromCamera(CameraImage image) {
    if (_controller == null || _cameraDescription == null) return null;

    final sensorOrientation = _cameraDescription!.sensorOrientation;
    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<void> _onVerificationComplete() async {
    setState(() {
      _isProcessingSuccess = true;
      _statusMessage = '3 Blinks verified! Capturing verification photo...';
    });

    String? capturedImagePath;
    try {
      await _controller?.stopImageStream();
      await Future.delayed(const Duration(milliseconds: 150));
      if (_controller != null && _controller!.value.isInitialized) {
        final XFile photo = await _controller!.takePicture();
        capturedImagePath = photo.path;
      }
    } catch (e) {
      debugPrint('Error capturing verification photo: $e');
    }

    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      Navigator.pop(context, {
        'isVerified': true,
        'imagePath': capturedImagePath,
      });
    }
  }

  @override
  void dispose() {
    _faceDetector.close();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navBarBgColor = Color(0xFF0F3966);
    const activeTealColor = Color(0xFF2DD4BF);
    const successGreen = Color(0xFF10B981);

    return Scaffold(
      backgroundColor: navBarBgColor,
      appBar: AppBar(
        backgroundColor: navBarBgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context, {'isVerified': false}),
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
            const SizedBox(height: 14),

            // Top Status Badge
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: _isProcessingSuccess
                      ? successGreen.withValues(alpha: 0.2)
                      : (_blinkCount > 0
                      ? Colors.amber.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.1)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isProcessingSuccess
                        ? successGreen
                        : (_blinkCount > 0 ? Colors.amberAccent : activeTealColor),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isProcessingSuccess
                          ? Icons.check_circle_rounded
                          : Icons.visibility_rounded,
                      color: _isProcessingSuccess
                          ? successGreen
                          : (_blinkCount > 0 ? Colors.amberAccent : activeTealColor),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _isProcessingSuccess
                              ? successGreen
                              : (_blinkCount > 0 ? Colors.amberAccent : Colors.white),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Oval Camera Feed
            Expanded(
              child: Center(
                child: Container(
                  width: 270,
                  height: 350,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(135),
                    border: Border.all(
                      color: _isProcessingSuccess
                          ? successGreen
                          : (_blinkCount > 0 ? Colors.amberAccent : activeTealColor),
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
                      child: CircularProgressIndicator(color: activeTealColor),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}