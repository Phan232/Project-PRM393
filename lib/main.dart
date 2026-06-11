import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shop_app/frontend/auth/splash_screen.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';
import 'package:shop_app/backend/firebase/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop App - Pharmacy',
      theme: AppTheme.lightTheme(),
      home: const SplashScreen(),
    );
  }
}