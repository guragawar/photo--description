import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final String _url = 'ws://localhost:8000/ws/guide'; // Forward port 8000 on remote to local

  Stream<dynamic>? get stream => _channel?.stream;

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_url));
      debugPrint('WebSocket connected to $_url');
    } catch (e) {
      debugPrint('WebSocket connection error: $e');
    }
  }

  void sendFrame(Uint8List frameBytes) {
    if (_channel != null) {
      _channel!.sink.add(frameBytes);
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
