import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'services/api_service_new.dart';
import 'services/auth_service.dart';
import 'services/socket_service.dart';
import 'services/offline_queue.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env.production');
  
  final apiService = ApiService();
  apiService.init();
  
  final authService = AuthService(apiService: apiService, secureStorage: const FlutterSecureStorage());
  await authService.autoLogin();
  
  runApp(MyApp(apiService: apiService, authService: authService));
}

class MyApp extends StatelessWidget {
  final ApiService apiService;
  final AuthService authService;

  const MyApp({required this.apiService, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        Provider<AuthService>.value(value: authService),
        Provider<SocketService>(create: (_) => SocketService()),
        Provider<OfflineQueue>(create: (_) => OfflineQueue(secureStorage: const FlutterSecureStorage())),
      ],
      child: MaterialApp(
        title: 'MessMate',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage();

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _initializeSocket();
  }

  void _initializeSocket() {
    final apiService = Provider.of<ApiService>(context, listen: false);
    final socketService = Provider.of<SocketService>(context, listen: false);
    final token = apiService.getToken();
    if (token != null) {
      socketService.connect(token, apiService.getSocketUrl());
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('MessMate ✅')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Backend Integration Complete!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('Connected to: ${apiService.getBaseUrl()}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _showStatus(context),
              child: const Text('Check Status'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatus(BuildContext context) {
    final apiService = Provider.of<ApiService>(context, listen: false);
    final socketService = Provider.of<SocketService>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('API: ${apiService.getBaseUrl()}', style: const TextStyle(fontSize: 12)),
            Text('Socket: ${apiService.getSocketUrl()}', style: const TextStyle(fontSize: 12)),
            Text('Socket Connected: ${socketService.isConnected ? "✅" : "❌"}', style: const TextStyle(fontSize: 12)),
            Text('Token: ${apiService.getToken()?.substring(0, 10)}...', style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
