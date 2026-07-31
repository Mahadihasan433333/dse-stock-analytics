import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/stock.dart';

class WebSocketService {
  static const String wsUrl = "ws://127.0.0.1:8000/ws/live";
  WebSocketChannel? _channel;
  final StreamController<List<Stock>> _controller = StreamController<List<Stock>>.broadcast();

  Stream<List<Stock>> get stream => _controller.stream;

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _channel!.stream.listen(
        (message) {
          try {
            final Map<String, dynamic> decoded = json.decode(message);
            if (decoded['type'] == 'live_stocks_update' && decoded['data'] != null) {
              final List<dynamic> list = decoded['data'];
              final stocks = list.map((item) => Stock.fromJson(item)).toList();
              _controller.add(stocks);
            }
          } catch (_) {}
        },
        onError: (err) {
          _reconnectLater();
        },
        onDone: () {
          _reconnectLater();
        },
      );
    } catch (_) {
      _reconnectLater();
    }
  }

  void _reconnectLater() {
    Future.delayed(const Duration(seconds: 5), () {
      connect();
    });
  }

  void dispose() {
    _channel?.sink.close();
    _controller.close();
  }
}
