import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'onboarding_screen.dart';
import '../services/api_service.dart';

class LivenessScreen extends StatefulWidget {
  const LivenessScreen({super.key});

  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> with SingleTickerProviderStateMixin {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isVerifying = false;
  bool _isSuccess = false;
  bool _isSimulationMode = false;
  String _statusMessage = "Initializing camera...";
  Timer? _timer;
  
  // Animation controller for the scanner line in simulation mode
  late AnimationController _scannerAnimationController;

  @override
  void initState() {
    super.initState();
    _scannerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _enableSimulationMode("No camera found. Running in simulation mode.");
        return;
      }

      // Try to find the front-facing camera
      CameraDescription? frontCamera;
      for (var camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.front) {
          frontCamera = camera;
          break;
        }
      }
      frontCamera ??= cameras.first;

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _statusMessage = "Align your face and smile widely!";
        });
        _startVerificationLoop();
      }
    } catch (e) {
      _enableSimulationMode("Camera initialization failed. Running in simulation mode.");
    }
  }

  void _enableSimulationMode(String reason) {
    if (mounted) {
      setState(() {
        _isSimulationMode = true;
        _isCameraInitialized = false;
        _statusMessage = reason;
      });
    }
  }

  void _startVerificationLoop() {
    _timer = Timer.periodic(const Duration(milliseconds: 1200), (timer) async {
      if (_isVerifying || !_isCameraInitialized || _controller == null || !_controller!.value.isInitialized) {
        return;
      }
      
      setState(() {
        _isVerifying = true;
      });

      try {
        final image = await _controller!.takePicture();
        final bytes = await image.readAsBytes();
        final result = await ApiService.verifyLiveness(bytes);

        if (mounted) {
          setState(() {
            _statusMessage = result['message'] ?? "Processing liveness...";
          });

          if (result['verified'] == true) {
            _timer?.cancel();
            _triggerSuccess();
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _statusMessage = "Network error. Retrying...";
          });
        }
      } finally {
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
        }
      }
    });
  }

  void _triggerSuccess() {
    setState(() {
      _isSuccess = true;
      _statusMessage = "Liveness Verified!";
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
      }
    });
  }

  Future<void> _simulateVerification() async {
    setState(() {
      _isVerifying = true;
      _statusMessage = "Scanning face expression...";
    });

    // Simulate scanning delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      _triggerSuccess();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    _scannerAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0614), Color(0xFF1B0B2E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFF2A54), Color(0xFF8E2DE2)],
                      ).createShader(bounds),
                      child: const Text(
                        "Liveness Verification",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Aura AI dating secures your profile using smart facial checking.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),

              // Camera Circle or Simulation View
              Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isSuccess 
                          ? const Color(0xFF00FF87) 
                          : const Color(0xFFFF2A54).withOpacity(0.8),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSuccess ? const Color(0xFF00FF87) : const Color(0xFFFF2A54))
                            .withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_isCameraInitialized && _controller != null)
                          CameraPreview(_controller!)
                        else
                          // Simulation placeholder face visualizer
                          Container(
                            color: Colors.black45,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.face_retouching_natural,
                                  size: 140,
                                  color: Colors.white.withOpacity(0.2),
                                ),
                                AnimatedBuilder(
                                  animation: _scannerAnimationController,
                                  builder: (context, child) {
                                    return Positioned(
                                      top: _scannerAnimationController.value * 280,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 4,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              _isSuccess ? const Color(0xFF00FF87) : const Color(0xFFFF2A54),
                                              Colors.transparent
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        
                        // Transparent Dark Ring Overlay
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.black.withOpacity(0.2),
                              width: 20,
                            ),
                          ),
                        ),

                        // Success Overlay
                        if (_isSuccess)
                          Container(
                            color: Colors.black.withOpacity(0.5),
                            child: const Center(
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 90,
                                color: Color(0xFF00FF87),
                              ),
                            ),
                          )
                        else if (_isVerifying)
                          Container(
                            color: Colors.black.withOpacity(0.2),
                            child: const SpinKitDoubleBounce(
                              color: Color(0xFFFF2A54),
                              size: 70,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Status and Interaction Panel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _isSuccess 
                            ? Icons.verified_user_rounded 
                            : (_isSimulationMode ? Icons.videocam_off_rounded : Icons.face_rounded),
                        color: _isSuccess ? const Color(0xFF00FF87) : const Color(0xFFFF2A54),
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _isSuccess ? const Color(0xFF00FF87) : Colors.white,
                        ),
                      ),
                      if (_isSimulationMode && !_isSuccess) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _isVerifying ? null : _simulateVerification,
                          icon: const Icon(Icons.flash_on),
                          label: const Text(
                            "Simulate Verification Scan (Smile!)",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF2A54),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
