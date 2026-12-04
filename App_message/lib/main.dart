import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/chat_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AppMessageApp());
}

class AppMessageApp extends StatelessWidget {
  const AppMessageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiBot - App Message',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const ChatScreen(),
    );
  }
}
