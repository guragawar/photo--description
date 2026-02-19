import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/copy_result.dart';

import 'dart:typed_data';

class CopyProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  CopyResult? _result;
  dynamic _currentImage; // File or XFile
  Uint8List? _enhancedImage; // Add this
  bool _isLoading = false;
  bool _isEnhancing = false; // Add this
  String? _error;
  String _mode = 'social'; // 'social', 'business', or 'description'

  CopyResult? get result => _result;
  dynamic get currentImage => _currentImage;
  Uint8List? get enhancedImage => _enhancedImage; // Add this
  bool get isLoading => _isLoading;
  bool get isEnhancing => _isEnhancing; // Add this
  String? get error => _error;
  String get mode => _mode;

  void setMode(String newMode) {
    if (_mode != newMode && (newMode == 'social' || newMode == 'business' || newMode == 'description')) {
      _mode = newMode;
      notifyListeners();
    }
  }

  Future<bool> generateCopy(dynamic image) async {
    _isLoading = true;
    _error = null;
    _currentImage = image;
    _enhancedImage = null; // Reset enhanced image
    notifyListeners();

    try {
      _result = await _apiService.generateCopy(image, _mode);
      return true;
    } catch (e) {
      debugPrint('Error: $e');
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> enhanceImage() async {
    if (_currentImage == null) return;
    
    _isEnhancing = true;
    notifyListeners();
    
    try {
      // Create a prompt based on mode or just generic enhancement
      String prompt = "High quality, 8k resolution, detailed, professional photo";
      if (_mode == 'business') {
        prompt = "Professional product photography, studio lighting, clean background, 8k";
      } else if (_mode == 'description') {
        prompt = "Hyper-realistic, extremely detailed, sharp focus, 8k resolution";
      } else {
        prompt = "Cinematic lighting, atmospheric, high quality, 8k, detailed texture";
      }
      
      _enhancedImage = await _apiService.enhanceImage(_currentImage, prompt);
    } catch (e) {
      debugPrint('Error enhancing: $e');
      _error = "Enhancement failed: $e";
    } finally {
      _isEnhancing = false;
      notifyListeners();
    }
  }
}
