import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/config/app_config.dart';
import 'dart:convert';

class WebSocketService {
  WebSocketChannel? _channel;
  Function(Map<String, dynamic>)? onMessage;
  Function()? onConnected;
  Function()? onDisconnected;

  bool get isConnected => _channel != null;

  void connect(String token) {
    try {
      final wsUrl = '${AppConfig.wsBaseUrl}/orders/?token=$token';
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            onMessage?.call(data);
          } catch (e) {
            print('WebSocket message decode error: $e');
          }
        },
        onDone: () {
          print('WebSocket connection closed');
          onDisconnected?.call();
          _channel = null;
        },
        onError: (error) {
          print('WebSocket error: $error');
          onDisconnected?.call();
          _channel = null;
        },
      );

      onConnected?.call();
      print('WebSocket connected');
    } catch (e) {
      print('WebSocket connection error: $e');
      onDisconnected?.call();
    }
  }

  void send(Map<String, dynamic> data) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    print('WebSocket disconnected');
  }

  // Subscribe to specific order updates
  void subscribeToOrders() {
    send({'type': 'subscribe', 'channel': 'orders'});
  }

  // Subscribe to inventory updates
  void subscribeToInventory() {
    send({'type': 'subscribe', 'channel': 'inventory'});
  }
}
