import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/websocket_service.dart';
import '../providers/copy_provider.dart';
import 'result_page.dart';
import 'style_manager_page.dart';

class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  final WebSocketService _wsService = WebSocketService();
  String _guidanceText = "Align subject in frame...";
  Timer? _frameTimer;
  bool _isProcessingFrame = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _wsService.connect();
    _listenToGuidance();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _controller = CameraController(_cameras![0], ResolutionPreset.medium);
      await _controller!.initialize();
      if (mounted) {
        setState(() {});
        _startFrameStreaming();
      }
    }
  }

  void _listenToGuidance() {
    _wsService.stream?.listen((message) {
      if (mounted) {
        setState(() {
          _guidanceText = message.toString();
        });
      }
    });
  }

  void _startFrameStreaming() {
    // Send a frame every 0.5 second for smoother feel (Mock can handle it)
    _frameTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (_controller == null || !_controller!.value.isInitialized || _isProcessingFrame) return;

      _isProcessingFrame = true;
      try {
        // Still using takePicture for simplicity in Mock mode
        XFile image = await _controller!.takePicture();
        Uint8List bytes = await image.readAsBytes();
        _wsService.sendFrame(bytes);
      } catch (e) {
        // debugPrint("Error sending frame: $e"); // Suppress spam logs
      } finally {
        _isProcessingFrame = false;
      }
    });
  }

  Future<void> _captureAndGenerate() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    // Stop streaming frames while processing final image
    _frameTimer?.cancel();
    _wsService.disconnect();

    try {
      final XFile image = await _controller!.takePicture();
      // On web, we cannot use File(image.path) because dart:io is not supported.
      // We should pass the XFile directly to the provider/service.
      // Refactoring provider and service to accept dynamic or XFile.
      
      if (!mounted) return;

      // Show loading overlay
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          ),
        );
      }

      final provider = Provider.of<CopyProvider>(context, listen: false);
      
      // Pass XFile directly. The provider and API service now handle it.
      // Note: CopyProvider.generateCopy signature needs update or we cast here if it accepts dynamic.
      // Assuming we updated provider to accept dynamic or XFile.
      final success = await provider.generateCopy(image); 

      if (!mounted) return;
      
      // Dismiss loading dialog
      Navigator.of(context, rootNavigator: true).pop(); // Ensure we pop the dialog context

      if (success) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ResultPage()),
        ).then((_) {
          // Resume streaming when coming back
          _wsService.connect();
          _listenToGuidance();
          _startFrameStreaming();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${provider.error}')),
        );
        // Resume streaming on error
        _wsService.connect();
        _listenToGuidance();
        _startFrameStreaming();
      }
    } catch (e) {
      debugPrint("Capture error: $e");
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // Dismiss dialog if open
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _wsService.disconnect();
    _frameTimer?.cancel();
    super.dispose();
  }

  Widget _buildModeButton(BuildContext context, String label, String modeValue, CopyProvider provider) {
    final isSelected = provider.mode == modeValue;
    return GestureDetector(
      onTap: () => provider.setMode(modeValue),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black, // Dark background for camera feel
      body: Stack(
        children: [
          // Camera Preview (Full Screen)
          SizedBox.expand(
            child: CameraPreview(_controller!),
          ),
          
          // Top Controls (Mode & Style)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10, // Safe area
            right: 20,
            child: Consumer<CopyProvider>(
              builder: (context, provider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildModeButton(context, 'Social', 'social', provider),
                          _buildModeButton(context, 'Business', 'business', provider),
                          _buildModeButton(context, 'Description', 'description', provider),
                        ],
                      ),
                    ),
                    if (provider.mode == 'business')
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: FloatingActionButton.small(
                          heroTag: 'style_manager',
                          onPressed: () {
                             Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const StyleManagerPage()),
                              );
                          },
                          backgroundColor: Colors.black.withOpacity(0.5),
                          child: const Icon(Icons.style, color: Colors.white),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          // Overlay Guidance
          Positioned(
            bottom: 150,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _guidanceText,
                style: const TextStyle(
                  color: Colors.white, 
                  fontSize: 18, 
                  fontWeight: FontWeight.bold
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // Capture Button
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton.large(
                onPressed: _captureAndGenerate,
                backgroundColor: Colors.white,
                child: const Icon(Icons.camera_alt, color: Colors.black, size: 40),
              ),
            ),
          )
        ],
      ),
    );
  }
}
