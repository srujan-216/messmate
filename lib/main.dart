import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/app_provider.dart';
import 'services/api_client.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

void main() async {
  // Load environment variables from .env file
  // Try .env.production first (for Vercel), fallback to .env or .env.development
  try {
    await dotenv.load(fileName: ".env.production");
  } catch (_) {
    try {
      await dotenv.load(fileName: ".env");
    } catch (_) {
      await dotenv.load(fileName: ".env.development");
    }
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AppProvider(),
        ),
      ],
      child: const MessMate(),
    ),
  );
}

class MessMate extends StatelessWidget {
  const MessMate({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Lets api_client return the user to login from outside the widget
      // tree when a token expires.
      navigatorKey: Session.navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MessMate',
      theme: AppTheme.build(),
      home: const LoginScreen(),
    );
  }
}