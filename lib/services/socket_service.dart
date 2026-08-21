import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:async';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  late IO.Socket socket;
  bool _isConnected = false;
  
  final _connectionController = StreamController<bool>.broadcast();
  final _mealController = StreamController<Map<String, dynamic>>.broadcast();
  final _walletController = StreamController<Map<String, dynamic>>.broadcast();
  final _bookingController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<bool> get onConnectionChanged => _connectionController.stream;
  Stream<Map<String, dynamic>> get onMealUpdate => _mealController.stream;
  Stream<Map<String, dynamic>> get onWalletUpdate => _walletController.stream;
  Stream<Map<String, dynamic>> get onBookingUpdate => _bookingController.stream;

  bool get isConnected => _isConnected;

  void connect(String token, String url) {
    print('🔌 Connecting Socket.IO: $url');
    socket = IO.io(url, IO.OptionBuilder().setTransports(['websocket', 'polling']).disableAutoConnect().setAuth({'token': token}).build());

    socket.on('connect', (_) { _isConnected = true; _connectionController.add(true); print('✅ Socket connected'); });
    socket.on('disconnect', (_) { _isConnected = false; _connectionController.add(false); print('❌ Socket disconnected'); });
    socket.on('mealUpdate', (d) => _mealController.add(d));
    socket.on('walletUpdate', (d) => _walletController.add(d));
    socket.on('bookingUpdate', (d) => _bookingController.add(d));
    
    socket.connect();
  }

  void disconnect() {
    socket.disconnect();
    _isConnected = false;
    _connectionController.add(false);
  }

  void dispose() {
    _connectionController.close();
    _mealController.close();
    _walletController.close();
    _bookingController.close();
  }
}
